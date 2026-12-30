// language: metal1.0
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct type_5 {
    metal::float4x3 inner[2];
};
struct type_7 {
    metal::float3x4 inner[2];
};
struct Data {
    metal::float3x4 one;
    type_7 many;
    uint index;
    char _pad3[12];
};
struct Results {
    metal::packed_float3 column;
    float component;
    metal::packed_float3 product;
    float extracted;
};

void main_1(
    constant Data& source,
    device Data& stored,
    device Data& composed,
    device Results& results
) {
    uint _e12 = source.index;
    metal::float3x4 _e14 = source.one;
    type_7 _e18 = source.many;
    type_5 _e23 = type_5 {{metal::transpose(_e18.inner[0]), metal::transpose(_e18.inner[1])}};
    float _e28 = source.many.inner[_e12][0][_e12];
    float _e31 = source.many.inner[_e12][1][_e12];
    float _e34 = source.many.inner[_e12][2][_e12];
    metal::float3 _e35 = metal::float3(_e28, _e31, _e34);
    float _e40 = source.many.inner[1u][2u][3u];
    Data _e41 = source;
    metal::float4x3 _e52 = metal::transpose(_e41.one);
    composed = Data {metal::transpose(metal::transpose(Data {metal::transpose(metal::float4x3(_e52[0], _e52[1], _e52[2], metal::float3(_e52[3].x, 1.0, _e52[3].z))), _e41.many, _e41.index}.one)), type_7 {{metal::transpose(_e23.inner[0]), metal::transpose(_e23.inner[1])}}, _e12};
    stored.many = type_7 {{metal::transpose(_e23.inner[0]), metal::transpose(_e23.inner[1])}};
    stored.one = metal::transpose(metal::transpose(_e41.one));
    stored.many.inner[0u][0][_e12] = _e35.x;
    stored.many.inner[0u][1][_e12] = _e35.y;
    stored.many.inner[0u][2][_e12] = _e35.z;
    stored.many.inner[_e12][2u][3u] = 2.0;
    results.column = _e35;
    results.component = _e40;
    results.product = metal::transpose(_e14) * metal::float4(1.0, 2.0, 3.0, 1.0);
    results.extracted = metal::transpose(_e41.many.inner[1])[3].x;
    return;
}

kernel void main_(
  constant Data& source [[user(fake0)]]
, device Data& stored [[user(fake0)]]
, device Data& composed [[user(fake0)]]
, device Results& results [[user(fake0)]]
) {
    main_1(source, stored, composed, results);
}
