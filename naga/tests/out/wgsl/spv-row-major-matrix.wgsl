struct Data {
    one: mat3x4<f32>,
    many: array<mat3x4<f32>, 2>,
    index: u32,
}

struct Results {
    column: vec3<f32>,
    component: f32,
    product: vec3<f32>,
    extracted: f32,
}

@group(0) @binding(0)
var<uniform> source: Data;
@group(0) @binding(1)
var<storage, read_write> stored: Data;
@group(0) @binding(2)
var<storage, read_write> composed: Data;
@group(0) @binding(3)
var<storage, read_write> results: Results;

fn main_1() {
    let _e12 = source.index;
    let _e14 = source.one;
    let _e18 = source.many;
    let _e23 = array<mat4x3<f32>, 2>(transpose(_e18[0]), transpose(_e18[1]));
    let _e28 = source.many[_e12][0][_e12];
    let _e31 = source.many[_e12][1][_e12];
    let _e34 = source.many[_e12][2][_e12];
    let _e35 = vec3<f32>(_e28, _e31, _e34);
    let _e40 = source.many[1u][2u][3u];
    let _e41 = source;
    let _e52 = transpose(_e41.one);
    composed = Data(transpose(transpose(Data(transpose(mat4x3<f32>(_e52[0], _e52[1], _e52[2], vec3<f32>(_e52[3].x, 1f, _e52[3].z))), _e41.many, _e41.index).one)), array<mat3x4<f32>, 2>(transpose(_e23[0]), transpose(_e23[1])), _e12);
    stored.many = array<mat3x4<f32>, 2>(transpose(_e23[0]), transpose(_e23[1]));
    stored.one = transpose(transpose(_e41.one));
    stored.many[0u][0][_e12] = _e35.x;
    stored.many[0u][1][_e12] = _e35.y;
    stored.many[0u][2][_e12] = _e35.z;
    stored.many[_e12][2u][3u] = 2f;
    results.column = _e35;
    results.component = _e40;
    results.product = (transpose(_e14) * vec4<f32>(1f, 2f, 3f, 1f));
    results.extracted = transpose(_e41.many[1])[3].x;
    return;
}

@compute @workgroup_size(1, 1, 1)
fn main() {
    main_1();
}
