#version 310 es

precision highp float;
precision highp int;

layout(local_size_x = 1, local_size_y = 1, local_size_z = 1) in;

struct Data {
    mat3x4 one;
    mat3x4 many[2];
    uint index;
};
struct Results {
    vec3 column;
    float component;
    vec3 product;
    float extracted;
};
layout(std140) uniform Data_block_0Compute { Data _group_0_binding_0_cs; };

layout(std430) buffer Data_block_1Compute { Data _group_0_binding_1_cs; };

layout(std430) buffer Data_block_2Compute { Data _group_0_binding_2_cs; };

layout(std430) buffer Results_block_3Compute { Results _group_0_binding_3_cs; };


void main_1() {
    uint _e12 = _group_0_binding_0_cs.index;
    mat3x4 _e14 = _group_0_binding_0_cs.one;
    mat3x4 _e18[2] = _group_0_binding_0_cs.many;
    mat4x3 _e23[2] = mat4x3[2](transpose(_e18[0]), transpose(_e18[1]));
    float _e28 = _group_0_binding_0_cs.many[_e12][0][_e12];
    float _e31 = _group_0_binding_0_cs.many[_e12][1][_e12];
    float _e34 = _group_0_binding_0_cs.many[_e12][2][_e12];
    vec3 _e35 = vec3(_e28, _e31, _e34);
    float _e40 = _group_0_binding_0_cs.many[1u][2u][3u];
    Data _e41 = _group_0_binding_0_cs;
    mat4x3 _e52 = transpose(_e41.one);
    _group_0_binding_2_cs = Data(transpose(transpose(Data(transpose(mat4x3(_e52[0], _e52[1], _e52[2], vec3(_e52[3].x, 1.0, _e52[3].z))), _e41.many, _e41.index).one)), mat3x4[2](transpose(_e23[0]), transpose(_e23[1])), _e12);
    _group_0_binding_1_cs.many = mat3x4[2](transpose(_e23[0]), transpose(_e23[1]));
    _group_0_binding_1_cs.one = transpose(transpose(_e41.one));
    _group_0_binding_1_cs.many[0u][0][_e12] = _e35.x;
    _group_0_binding_1_cs.many[0u][1][_e12] = _e35.y;
    _group_0_binding_1_cs.many[0u][2][_e12] = _e35.z;
    _group_0_binding_1_cs.many[_e12][2u][3u] = 2.0;
    _group_0_binding_3_cs.column = _e35;
    _group_0_binding_3_cs.component = _e40;
    _group_0_binding_3_cs.product = (transpose(_e14) * vec4(1.0, 2.0, 3.0, 1.0));
    _group_0_binding_3_cs.extracted = transpose(_e41.many[1])[3].x;
    return;
}

void main() {
    main_1();
}

