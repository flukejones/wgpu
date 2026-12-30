+++
category = "bug-fixes"
area = "naga"
+++

Fixed row-major matrices in SPIR-V input. Non-square matrices no longer fail to parse or validate, columns can be indexed dynamically, and stores and whole-struct loads are now transposed.
