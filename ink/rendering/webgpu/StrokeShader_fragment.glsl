#version 300 es

precision highp float;
precision highp int;

struct VertexOut {
    vec4 position;
    vec4 color;
    vec4 positionInStrokeCoordsAndSurfaceUV;
    vec3 aaPixelsPerDimensionAndAnimOffset;
    vec4 aaNormalizedToEdgeLRFB;
    vec4 aaOutsetPixelsLRFB;
};
struct TextureLayer {
    uint mappingMode;
    uint blendMode;
    uint stampingAnimationFrames;
    uint stampingAnimationRows;
    vec4 strokeToUvLinear;
    vec2 strokeToUvOffset;
    uint stampingAnimationColumns;
    uint stampingAnimationRepeatMode;
};
struct Uniforms {
    mat4x4 objectToNdcTransform;
    vec4 objectToCanvasLinear;
    vec4 colorOklab;
    vec4 positionUnpackingTransform;
    vec4 sideDerivativeUnpackingTransform;
    vec4 forwardDerivativeUnpackingTransform;
    int vertexStride;
    uint positionAndOpacityShiftOffset;
    int hclShiftOffset;
    int sideDerivativeAndLabelOffset;
    int forwardDerivativeAndLabelOffset;
    int surfaceUvAndPaintAnimationOffsetOffset;
    uint textureLayerCount;
    float paintAnimationProgress;
    uint encodeOutputAsSrgb;
    uint padding0_;
    uint padding1_;
    uint padding2_;
    TextureLayer layers[4];
};
const uint MAX_TEXTURE_LAYERS = 4u;
const uint TEXTURE_MAPPING_MODE_TILING = 0u;
const uint TEXTURE_MAPPING_MODE_STAMPING = 1u;
const uint ANIMATION_REPEAT_MODE_RESTART = 0u;
const uint ANIMATION_REPEAT_MODE_REVERSE = 1u;
const uint BLEND_MODE_MODULATE = 0u;
const uint BLEND_MODE_DST_IN = 1u;
const uint BLEND_MODE_DST_OUT = 2u;
const uint BLEND_MODE_SRC_ATOP = 3u;
const uint BLEND_MODE_SRC_IN = 4u;
const uint BLEND_MODE_SRC_OVER = 5u;
const uint BLEND_MODE_DST_OVER = 6u;
const uint BLEND_MODE_SRC = 7u;
const uint BLEND_MODE_DST = 8u;
const uint BLEND_MODE_SRC_OUT = 9u;
const uint BLEND_MODE_DST_ATOP = 10u;
const uint BLEND_MODE_XOR = 11u;

layout(std140) uniform Uniforms_block_0Fragment { Uniforms _group_0_binding_0_fs; };

uniform highp sampler2D _group_0_binding_2_fs;

uniform highp sampler2D _group_0_binding_3_fs;

uniform highp sampler2D _group_0_binding_4_fs;

uniform highp sampler2D _group_0_binding_5_fs;

smooth in vec4 _vs2fs_location0;
smooth in vec4 _vs2fs_location1;
smooth in vec3 _vs2fs_location2;
smooth in vec4 _vs2fs_location3;
smooth in vec4 _vs2fs_location4;
layout(location = 0) out vec4 _fs2p_location0;

vec4 blend(vec4 src, vec4 dst, uint mode) {
    vec4 result = vec4(0.0);
    switch(mode) {
        case 0u: {
            result = (src * dst);
            break;
        }
        case 1u: {
            result = (dst * src.w);
            break;
        }
        case 2u: {
            result = (dst * (1.0 - src.w));
            break;
        }
        case 3u: {
            result = ((src * dst.w) + (dst * (1.0 - src.w)));
            break;
        }
        case 4u: {
            result = (src * dst.w);
            break;
        }
        case 5u: {
            result = (src + (dst * (1.0 - src.w)));
            break;
        }
        case 6u: {
            result = (dst + (src * (1.0 - dst.w)));
            break;
        }
        case 7u: {
            result = src;
            break;
        }
        case 8u: {
            result = dst;
            break;
        }
        case 9u: {
            result = (src * (1.0 - dst.w));
            break;
        }
        case 10u: {
            result = ((dst * src.w) + (src * (1.0 - dst.w)));
            break;
        }
        case 11u: {
            result = ((src * (1.0 - dst.w)) + (dst * (1.0 - src.w)));
            break;
        }
        default: {
            result = src;
            break;
        }
    }
    vec4 _e50 = result;
    return _e50;
}

float calculateAnimationRestartModeFrameIndex(float progress, float numFrames) {
    return floor((fract(progress) * numFrames));
}

float calculateAnimationReverseModeFrameIndex(float progress_1, float numFrames_1) {
    float zigzag = abs(((2.0 * fract((progress_1 + 0.5))) - 1.0));
    return floor(((zigzag * (numFrames_1 - 1.0)) + 0.5));
}

vec2 calculateStampingTextureUv(vec2 surfaceUv, float particleAnimationOffset, float textureAnimationProgress, uint numTextureAnimationFrames, uint numTextureAnimationRows, uint numTextureAnimationColumns, uint animationRepeatMode) {
    bool local_1 = false;
    bool local_2 = false;
    float frameIndex = 0.0;
    if (!((numTextureAnimationFrames <= 1u))) {
        local_1 = (numTextureAnimationRows == 0u);
    } else {
        local_1 = true;
    }
    bool _e15 = local_1;
    if (!(_e15)) {
        local_2 = (numTextureAnimationColumns == 0u);
    } else {
        local_2 = true;
    }
    bool _e22 = local_2;
    if (_e22) {
        return surfaceUv;
    }
    float rawProgress = (textureAnimationProgress + particleAnimationOffset);
    float numFrames_2 = float(numTextureAnimationFrames);
    if ((animationRepeatMode == ANIMATION_REPEAT_MODE_REVERSE)) {
        float _e29 = calculateAnimationReverseModeFrameIndex(rawProgress, numFrames_2);
        frameIndex = _e29;
    } else {
        float _e30 = calculateAnimationRestartModeFrameIndex(rawProgress, numFrames_2);
        frameIndex = _e30;
    }
    float numRows = float(numTextureAnimationRows);
    float numColumns = float(numTextureAnimationColumns);
    float _e33 = frameIndex;
    float frameRow = floor((_e33 / numColumns));
    float _e36 = frameIndex;
    float frameColumn = floor(((_e36 - (frameRow * numColumns)) + 0.5));
    return ((surfaceUv + vec2(frameColumn, frameRow)) / vec2(numColumns, numRows));
}

vec4 convertOklabToLinearSrgb(vec4 oklabUnpremul) {
    vec3 lab = oklabUnpremul.xyz;
    vec3 lms_cbrt = vec3(dot(lab, vec3(1.0, 0.39633778, 0.21580376)), dot(lab, vec3(1.0, -0.105561346, -0.06385417)), dot(lab, vec3(1.0, -0.08948418, -1.2914855)));
    vec3 lms = ((lms_cbrt * lms_cbrt) * lms_cbrt);
    return vec4(dot(lms, vec3(4.0767417, -3.3077116, 0.23096994)), dot(lms, vec3(-1.268438, 2.6097574, -0.34131938)), dot(lms, vec3(-0.0041960864, -0.7034186, 1.7076147)), oklabUnpremul.w);
}

float targetAntialiasingPixelOutset(float widthInPixels) {
    return mix(0.5, 0.707107, clamp((2.0 * (widthInPixels - 0.5)), 0.0, 1.0));
}

float simulatedPixelCoverage(vec2 pixelsPerDimension, vec4 normalizedToEdgeLRFB, vec4 outsetPixelsLRFB) {
    float _e4 = targetAntialiasingPixelOutset(pixelsPerDimension.x);
    vec4 fromEdge = (vec4(1.0) - normalizedToEdgeLRFB);
    vec4 outset = min((outsetPixelsLRFB / max(fromEdge, vec4(1e-6))), vec4(_e4));
    vec2 adjustedPixels = ((pixelsPerDimension + outset.xz) + outset.yw);
    float invEdgeWidth = (0.5 / _e4);
    vec4 pixelsToEdge = clamp(((adjustedPixels.xxyy * normalizedToEdgeLRFB) * invEdgeWidth), vec4(0.0), vec4(1.0));
    vec2 isInterior = step(vec2(1.9999), (normalizedToEdgeLRFB.xz + normalizedToEdgeLRFB.yw));
    vec2 coverage = mix(max(((pixelsToEdge.xz + pixelsToEdge.yw) - vec2(1.0)), vec2(0.0)), vec2(1.0), isInterior);
    return (coverage.x * coverage.y);
}

vec3 linearRgbToSrgb(vec3 rgb) {
    vec3 clamped = clamp(rgb, vec3(0.0), vec3(1.0));
    vec3 threshold = vec3(0.0031308);
    vec3 safeBase = max(clamped, threshold);
    vec3 low = (clamped * 12.92);
    vec3 high = ((1.055 * pow(safeBase, vec3(0.41666666))) - vec3(0.055));
    return mix(high, low, lessThanEqual(clamped, threshold));
}

vec4 encodePremulLinearToSrgb(vec4 premulLinear) {
    if ((premulLinear.w <= 0.0)) {
        return vec4(0.0, 0.0, 0.0, 0.0);
    }
    vec3 straight = (premulLinear.xyz / vec3(premulLinear.w));
    vec3 _e13 = linearRgbToSrgb(straight);
    return vec4((_e13 * premulLinear.w), premulLinear.w);
}

void main() {
    VertexOut in_ = VertexOut(gl_FragCoord, _vs2fs_location0, _vs2fs_location1, _vs2fs_location2, _vs2fs_location3, _vs2fs_location4);
    bool local = false;
    vec4 straightColor = vec4(0.0);
    float alpha = 0.0;
    vec4 blendedTexColor = vec4(0.0);
    uint layerIndex = 0u;
    vec2 normalizedTextureCoords = vec2(0.0);
    vec4 texColor = vec4(0.0);
    int _e3 = _group_0_binding_0_fs.sideDerivativeAndLabelOffset;
    if ((_e3 >= 0)) {
        int _e10 = _group_0_binding_0_fs.forwardDerivativeAndLabelOffset;
        local = (_e10 >= 0);
    } else {
        local = false;
    }
    bool aaEnabled = local;
    straightColor = in_.color;
    int _e19 = _group_0_binding_0_fs.hclShiftOffset;
    if ((_e19 >= 0)) {
        vec4 _e23 = convertOklabToLinearSrgb(in_.color);
        straightColor = _e23;
    }
    float _e25 = straightColor.w;
    alpha = _e25;
    if (aaEnabled) {
        float _e27 = alpha;
        float _e32 = simulatedPixelCoverage(in_.aaPixelsPerDimensionAndAnimOffset.xy, in_.aaNormalizedToEdgeLRFB, in_.aaOutsetPixelsLRFB);
        alpha = (_e27 * _e32);
    }
    uint _e36 = _group_0_binding_0_fs.textureLayerCount;
    if ((_e36 == 0u)) {
        uint _e41 = _group_0_binding_0_fs.encodeOutputAsSrgb;
        if ((_e41 != 0u)) {
            vec4 _e44 = straightColor;
            vec3 _e46 = linearRgbToSrgb(_e44.xyz);
            float _e47 = alpha;
            float _e49 = alpha;
            vec4 encoded = vec4((_e46 * _e47), _e49);
            float _e56 = alpha;
            _fs2p_location0 = ((_e56 > 0.0) ? encoded : vec4(0.0, 0.0, 0.0, 0.0));
            return;
        }
        vec4 _e60 = straightColor;
        float _e62 = alpha;
        float _e64 = alpha;
        _fs2p_location0 = vec4((_e60.xyz * _e62), _e64);
        return;
    }
    vec4 _e66 = straightColor;
    float _e68 = alpha;
    float _e70 = alpha;
    vec4 color = vec4((_e66.xyz * _e68), _e70);
    bool loop_init = true;
    while(true) {
        if (!loop_init) {
            uint _e153 = layerIndex;
            layerIndex = (_e153 + 1u);
        }
        loop_init = false;
        uint _e75 = layerIndex;
        uint _e78 = _group_0_binding_0_fs.textureLayerCount;
        if ((_e75 < _e78)) {
        } else {
            break;
        }
        {
            uint _e82 = layerIndex;
            TextureLayer layer = _group_0_binding_0_fs.layers[_e82];
            normalizedTextureCoords = vec2(0.0);
            switch(layer.mappingMode) {
                case 0u: {
                    mat2x2 strokeToUv = mat2x2(layer.strokeToUvLinear.xy, layer.strokeToUvLinear.zw);
                    normalizedTextureCoords = ((strokeToUv * in_.positionInStrokeCoordsAndSurfaceUV.xy) + layer.strokeToUvOffset);
                    break;
                }
                case 1u: {
                    float _e104 = _group_0_binding_0_fs.paintAnimationProgress;
                    vec2 _e109 = calculateStampingTextureUv(in_.positionInStrokeCoordsAndSurfaceUV.zw, in_.aaPixelsPerDimensionAndAnimOffset.z, _e104, layer.stampingAnimationFrames, layer.stampingAnimationRows, layer.stampingAnimationColumns, layer.stampingAnimationRepeatMode);
                    normalizedTextureCoords = _e109;
                    break;
                }
                default: {
                    normalizedTextureCoords = vec2(0.0, 0.0);
                    break;
                }
            }
            texColor = vec4(0.0);
            uint _e115 = layerIndex;
            switch(_e115) {
                case 0u: {
                    vec2 _e118 = normalizedTextureCoords;
                    vec4 _e119 = texture(_group_0_binding_2_fs, vec2(_e118));
                    texColor = _e119;
                    break;
                }
                case 1u: {
                    vec2 _e122 = normalizedTextureCoords;
                    vec4 _e123 = texture(_group_0_binding_3_fs, vec2(_e122));
                    texColor = _e123;
                    break;
                }
                case 2u: {
                    vec2 _e126 = normalizedTextureCoords;
                    vec4 _e127 = texture(_group_0_binding_4_fs, vec2(_e126));
                    texColor = _e127;
                    break;
                }
                case 3u: {
                    vec2 _e130 = normalizedTextureCoords;
                    vec4 _e131 = texture(_group_0_binding_5_fs, vec2(_e130));
                    texColor = _e131;
                    break;
                }
                default: {
                    texColor = vec4(0.0, 0.0, 0.0, 0.0);
                    break;
                }
            }
            uint _e137 = layerIndex;
            if ((_e137 == 0u)) {
                vec4 _e140 = texColor;
                blendedTexColor = _e140;
            } else {
                vec4 _e141 = blendedTexColor;
                vec4 _e142 = texColor;
                uint _e145 = layerIndex;
                uint _e150 = _group_0_binding_0_fs.layers[(_e145 - 1u)].blendMode;
                vec4 _e151 = blend(_e141, _e142, _e150);
                blendedTexColor = _e151;
            }
        }
    }
    vec4 _e155 = blendedTexColor;
    uint _e160 = _group_0_binding_0_fs.textureLayerCount;
    uint _e165 = _group_0_binding_0_fs.layers[(_e160 - 1u)].blendMode;
    vec4 _e166 = blend(_e155, color, _e165);
    uint _e169 = _group_0_binding_0_fs.encodeOutputAsSrgb;
    if ((_e169 != 0u)) {
        vec4 _e172 = encodePremulLinearToSrgb(_e166);
        _fs2p_location0 = _e172;
        return;
    }
    _fs2p_location0 = _e166;
    return;
}

