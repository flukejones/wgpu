#version 460
layout(local_size_x = 1, local_size_y = 1, local_size_z = 1) in;

struct _12
{
    mat3x4 _m0;
    mat3x4 _m1[2];
    uint _m2;
};

struct _13
{
    vec3 _m0;
    float _m1;
    vec3 _m2;
    float _m3;
};

layout(set = 0, binding = 0, std140) uniform _22_21
{
    _12 _m0;
} _21;

layout(set = 0, binding = 1, std430) buffer _25_24
{
    _12 _m0;
} _24;

layout(set = 0, binding = 2, std430) buffer _28_27
{
    _12 _m0;
} _27;

layout(set = 0, binding = 3, std430) buffer _31_30
{
    _13 _m0;
} _30;

void _34()
{
    mat4x3 _59[2] = mat4x3[](transpose(_21._m0._m1[0]), transpose(_21._m0._m1[1]));
    vec3 _68 = vec3(_21._m0._m1[_21._m0._m2][0u][_21._m0._m2], _21._m0._m1[_21._m0._m2][1u][_21._m0._m2], _21._m0._m1[_21._m0._m2][2u][_21._m0._m2]);
    mat4x3 _82 = transpose(_21._m0._m0);
    vec3 _86 = _82[3];
    _27._m0 = _12(transpose(transpose(_12(transpose(mat4x3(_82[0], _82[1], _82[2], vec3(_86.x, 1.0, _86.z))), _21._m0._m1, _21._m0._m2)._m0)), mat3x4[](transpose(_59[0]), transpose(_59[1])), _21._m0._m2);
    _24._m0._m1 = mat3x4[](transpose(_59[0]), transpose(_59[1]));
    _24._m0._m0 = transpose(transpose(_21._m0._m0));
    _24._m0._m1[0u][0u][_21._m0._m2] = _68.x;
    _24._m0._m1[0u][1u][_21._m0._m2] = _68.y;
    _24._m0._m1[0u][2u][_21._m0._m2] = _68.z;
    _24._m0._m1[_21._m0._m2][2u].w = 2.0;
    _30._m0._m0 = _68;
    _30._m0._m1 = _21._m0._m1[1u][2u].w;
    _30._m0._m2 = transpose(_21._m0._m0) * vec4(1.0, 2.0, 3.0, 1.0);
    _30._m0._m3 = transpose(_21._m0._m1[1])[3].x;
}

void main()
{
    _34();
}

