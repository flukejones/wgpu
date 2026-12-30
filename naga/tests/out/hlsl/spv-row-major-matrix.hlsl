struct Data {
    row_major float3x4 one;
    row_major float3x4 many[2];
    uint index;
    int _end_pad_0;
    int _end_pad_1;
    int _end_pad_2;
};

struct Results {
    float3 column;
    float component;
    float3 product;
    float extracted;
};

cbuffer source : register(b0) { Data source; }
RWByteAddressBuffer stored : register(u1);
RWByteAddressBuffer composed : register(u2);
RWByteAddressBuffer results : register(u3);

typedef float4x3 ret_Constructarray2_float4x3_[2];
ret_Constructarray2_float4x3_ Constructarray2_float4x3_(float4x3 arg0, float4x3 arg1) {
    float4x3 ret[2] = { arg0, arg1 };
    return ret;
}

Data ConstructData(float3x4 arg0, float3x4 arg1[2], uint arg2) {
    Data ret = (Data)0;
    ret.one = arg0;
    ret.many = arg1;
    ret.index = arg2;
    return ret;
}

typedef float3x4 ret_Constructarray2_float3x4_[2];
ret_Constructarray2_float3x4_ Constructarray2_float3x4_(float3x4 arg0, float3x4 arg1) {
    float3x4 ret[2] = { arg0, arg1 };
    return ret;
}

void main_1()
{
    uint _e12 = source.index;
    float3x4 _e14 = source.one;
    float3x4 _e18[2] = source.many;
    float4x3 _e23[2] = Constructarray2_float4x3_(transpose(_e18[0]), transpose(_e18[1]));
    float _e28 = source.many[_e12][0][_e12];
    float _e31 = source.many[_e12][1][_e12];
    float _e34 = source.many[_e12][2][_e12];
    float3 _e35 = float3(_e28, _e31, _e34);
    float _e40 = source.many[1u][2u][3u];
    Data _e41 = source;
    float4x3 _e52 = transpose(_e41.one);
    {
        Data _value2 = ConstructData(transpose(transpose(ConstructData(transpose(float4x3(_e52[0], _e52[1], _e52[2], float3(_e52[3].x, 1.0, _e52[3].z))), _e41.many, _e41.index).one)), Constructarray2_float3x4_(transpose(_e23[0]), transpose(_e23[1])), _e12);
        {
            float3x4 _value3 = _value2.one;
            composed.Store4(0+0, asuint(_value3[0]));
            composed.Store4(0+16, asuint(_value3[1]));
            composed.Store4(0+32, asuint(_value3[2]));
        }
        {
            float3x4 _value3[2] = _value2.many;
            {
                float3x4 _value4 = _value3[0];
                composed.Store4(48+0+0, asuint(_value4[0]));
                composed.Store4(48+0+16, asuint(_value4[1]));
                composed.Store4(48+0+32, asuint(_value4[2]));
            }
            {
                float3x4 _value4 = _value3[1];
                composed.Store4(48+48+0, asuint(_value4[0]));
                composed.Store4(48+48+16, asuint(_value4[1]));
                composed.Store4(48+48+32, asuint(_value4[2]));
            }
        }
        composed.Store(144, asuint(_value2.index));
    }
    {
        float3x4 _value2[2] = Constructarray2_float3x4_(transpose(_e23[0]), transpose(_e23[1]));
        {
            float3x4 _value3 = _value2[0];
            stored.Store4(48+0+0, asuint(_value3[0]));
            stored.Store4(48+0+16, asuint(_value3[1]));
            stored.Store4(48+0+32, asuint(_value3[2]));
        }
        {
            float3x4 _value3 = _value2[1];
            stored.Store4(48+48+0, asuint(_value3[0]));
            stored.Store4(48+48+16, asuint(_value3[1]));
            stored.Store4(48+48+32, asuint(_value3[2]));
        }
    }
    {
        float3x4 _value2 = transpose(transpose(_e41.one));
        stored.Store4(0+0, asuint(_value2[0]));
        stored.Store4(0+16, asuint(_value2[1]));
        stored.Store4(0+32, asuint(_value2[2]));
    }
    stored.Store(_e12*4+0+0u*48+48, asuint(_e35.x));
    stored.Store(_e12*4+16+0u*48+48, asuint(_e35.y));
    stored.Store(_e12*4+32+0u*48+48, asuint(_e35.z));
    stored.Store(3u*4+2u*16+_e12*48+48, asuint(2.0));
    results.Store3(0, asuint(_e35));
    results.Store(12, asuint(_e40));
    results.Store3(16, asuint(mul(float4(1.0, 2.0, 3.0, 1.0), transpose(_e14))));
    results.Store(28, asuint(transpose(_e41.many[1])[3].x));
    return;
}

[numthreads(1, 1, 1)]
void main()
{
    main_1();
}
