//! Conversions between row-major matrices in memory and column-major IR values.
//!
//! See the [module documentation](super) for the overall approach.

use alloc::vec::Vec;

use arrayvec::ArrayVec;

use super::{BlockContext, Error, Frontend, LookupHelper as _};
use crate::{
    arena::{Arena, Handle, UniqueArena},
    proc::Emitter,
};

/// How to access memory through a pointer into a row-major struct member.
///
/// The components of a row-major matrix need no special handling, since an
/// ordinary pointer can refer to them.
#[derive(Clone, Copy, Debug)]
pub(super) enum RowMajorPointer {
    /// A matrix, or an array of matrices, stored transposed.
    Transposed,

    /// A column of a matrix that is stored transposed.
    ///
    /// Its components aren't contiguous, so the pointer's expression refers to
    /// the whole matrix instead.
    Column { index: Handle<crate::Expression> },
}

impl<I: Iterator<Item = u32>> Frontend<I> {
    /// Load the value `pointer_id` refers to, where `pointer` is its expression.
    pub(super) fn load(
        &self,
        pointer_id: spirv::Word,
        pointer: Handle<crate::Expression>,
        ctx: &mut BlockContext,
        span: crate::Span,
    ) -> Result<Handle<crate::Expression>, Error> {
        match self.lookup_row_major_pointer.get(&pointer_id).copied() {
            None => Ok(ctx
                .expressions
                .append(crate::Expression::Load { pointer }, span)),
            Some(RowMajorPointer::Transposed) => {
                let ty = self.pointee_type(pointer_id)?;
                let value = ctx
                    .expressions
                    .append(crate::Expression::Load { pointer }, span);
                transpose_value(value, ty, &ctx.module.types, ctx.expressions, span)
            }
            Some(RowMajorPointer::Column { index }) => {
                let ty = self.pointee_type(pointer_id)?;
                let crate::TypeInner::Vector { size, .. } = ctx.module.types[ty].inner else {
                    return Err(Error::InvalidVectorType(ty));
                };
                let components = (0..size as u32)
                    .map(|row| {
                        let pointer = ctx.row_major_component(pointer, index, row, span);
                        ctx.expressions
                            .append(crate::Expression::Load { pointer }, span)
                    })
                    .collect();
                Ok(ctx
                    .expressions
                    .append(crate::Expression::Compose { ty, components }, span))
            }
        }
    }

    /// Store `value` where `pointer_id` refers to, where `pointer` is its expression.
    #[expect(clippy::too_many_arguments)]
    pub(super) fn store(
        &self,
        pointer_id: spirv::Word,
        pointer: Handle<crate::Expression>,
        value: Handle<crate::Expression>,
        ctx: &mut BlockContext,
        emitter: &mut Emitter,
        block: &mut crate::Block,
        span: crate::Span,
    ) -> Result<(), Error> {
        let mut stores = ArrayVec::<_, { crate::VectorSize::MAX }>::new();
        match self.lookup_row_major_pointer.get(&pointer_id).copied() {
            None => stores.push((pointer, value)),
            Some(RowMajorPointer::Transposed) => {
                let ty = transposed_type(self.pointee_type(pointer_id)?, &mut ctx.module.types);
                let value = transpose_value(value, ty, &ctx.module.types, ctx.expressions, span)?;
                stores.push((pointer, value));
            }
            Some(RowMajorPointer::Column { index }) => {
                let ty = self.pointee_type(pointer_id)?;
                let crate::TypeInner::Vector { size, .. } = ctx.module.types[ty].inner else {
                    return Err(Error::InvalidVectorType(ty));
                };
                for row in 0..size as u32 {
                    let component = ctx.expressions.append(
                        crate::Expression::AccessIndex {
                            base: value,
                            index: row,
                        },
                        span,
                    );
                    let pointer = ctx.row_major_component(pointer, index, row, span);
                    stores.push((pointer, component));
                }
            }
        }

        block.extend(emitter.finish(ctx.expressions));
        for (pointer, value) in stores {
            block.push(crate::Statement::Store { pointer, value }, span);
        }
        emitter.start(ctx.expressions);
        Ok(())
    }

    /// Return the type that the SPIR-V pointer `pointer_id` refers to.
    fn pointee_type(&self, pointer_id: spirv::Word) -> Result<Handle<crate::Type>, Error> {
        let pointer_type_id = self.lookup_expression.lookup(pointer_id)?.type_id;
        let pointee_type_id = self
            .lookup_type
            .lookup(pointer_type_id)?
            .base_id
            .ok_or(Error::InvalidAccessType(pointer_type_id))?;
        Ok(self.lookup_type.lookup(pointee_type_id)?.handle)
    }
}

impl BlockContext<'_> {
    /// Return a pointer to component `row` of a [`RowMajorPointer::Column`].
    fn row_major_component(
        &mut self,
        matrix: Handle<crate::Expression>,
        column: Handle<crate::Expression>,
        row: u32,
        span: crate::Span,
    ) -> Handle<crate::Expression> {
        let base = self.expressions.append(
            crate::Expression::AccessIndex {
                base: matrix,
                index: row,
            },
            span,
        );
        self.expressions.append(
            crate::Expression::Access {
                base,
                index: column,
            },
            span,
        )
    }
}

/// Return `ty`, a matrix or an array of matrices, with its matrices transposed.
pub(super) fn transposed_type(
    ty: Handle<crate::Type>,
    types: &mut UniqueArena<crate::Type>,
) -> Handle<crate::Type> {
    let inner = match types[ty].inner {
        crate::TypeInner::Matrix {
            columns,
            rows,
            scalar,
        } => crate::TypeInner::Matrix {
            columns: rows,
            rows: columns,
            scalar,
        },
        crate::TypeInner::Array { base, size, stride } => crate::TypeInner::Array {
            base: transposed_type(base, types),
            size,
            stride,
        },
        _ => return ty,
    };
    let name = types[ty].name.clone();
    let span = types.get_span(ty);
    types.insert(crate::Type { name, inner }, span)
}

/// Transpose `value`, a matrix or an array of matrices, to produce a `ty`.
pub(super) fn transpose_value(
    value: Handle<crate::Expression>,
    ty: Handle<crate::Type>,
    types: &UniqueArena<crate::Type>,
    expressions: &mut Arena<crate::Expression>,
    span: crate::Span,
) -> Result<Handle<crate::Expression>, Error> {
    let expr = match types[ty].inner {
        crate::TypeInner::Matrix { .. } => crate::Expression::Math {
            fun: crate::MathFunction::Transpose,
            arg: value,
            arg1: None,
            arg2: None,
            arg3: None,
        },
        crate::TypeInner::Array {
            base,
            size: crate::ArraySize::Constant(size),
            ..
        } => {
            let components = (0..size.get())
                .map(|index| {
                    let element = expressions
                        .append(crate::Expression::AccessIndex { base: value, index }, span);
                    transpose_value(element, base, types, expressions, span)
                })
                .collect::<Result<Vec<_>, _>>()?;
            crate::Expression::Compose { ty, components }
        }
        _ => return Err(Error::UnsupportedType(ty)),
    };
    Ok(expressions.append(expr, span))
}
