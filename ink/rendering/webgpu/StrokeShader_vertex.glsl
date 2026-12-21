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
struct GlVertexIn {
    vec4 positionAndOpacityShift;
    vec4 hclShift;
    vec4 sideDerivativeAndLabel;
    vec4 forwardDerivativeAndLabel;
    vec4 surfaceUvAndPaintAnimationOffset;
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

layout(std140) uniform Uniforms_block_0Vertex { Uniforms _group_0_binding_0_vs; };

layout(location = 0) in vec4 _p2vs_location0;
layout(location = 1) in vec4 _p2vs_location1;
layout(location = 2) in vec4 _p2vs_location2;
layout(location = 3) in vec4 _p2vs_location3;
layout(location = 4) in vec4 _p2vs_location4;
smooth out vec4 _vs2fs_location0;
smooth out vec4 _vs2fs_location1;
smooth out vec3 _vs2fs_location2;
smooth out vec4 _vs2fs_location3;
smooth out vec4 _vs2fs_location4;

float applyOpacityShift(float opacityShift_1, float baseOpacity) {
    return clamp(((opacityShift_1 + 1.0) * baseOpacity), 0.0, 1.0);
}

vec2 unpackFloat2PackedIntoUByte3_(vec4 unpackingTransform, vec3 packedValue0To255_) {
    float mixedXY = (packedValue0To255_.y / 16.0);
    vec2 unpacked = vec2(((16.0 * packedValue0To255_.x) + floor(mixedXY)), ((4096.0 * fract(mixedXY)) + packedValue0To255_.z));
    return ((unpackingTransform.yw * unpacked) + unpackingTransform.xz);
}

vec3 unpackSurfaceUvAndPaintAnimationOffset(vec4 packedValue0To255_1) {
    return vec3((vec2(((16.0 * packedValue0To255_1.x) + floor((packedValue0To255_1.y / 16.0))), ((4096.0 * fract((packedValue0To255_1.y / 16.0))) + packedValue0To255_1.z)) / vec2(4095.0)), (packedValue0To255_1.w / 240.0));
}

vec3 unpackPositionAndOpacityShift(vec4 unpackingTransform_1, vec4 packedValue0To255_2) {
    vec2 _e3 = unpackFloat2PackedIntoUByte3_(unpackingTransform_1, packedValue0To255_2.xyz);
    return vec3(_e3, ((packedValue0To255_2.w / 127.0) - 1.0));
}

vec3 unpackDerivativeAndLabel(vec4 unpackingTransform_2, vec4 packedValue0To255_3) {
    vec2 _e3 = unpackFloat2PackedIntoUByte3_(unpackingTransform_2, packedValue0To255_3.xyz);
    return vec3(_e3, (packedValue0To255_3.w - 128.0));
}

vec3 unpackHCLColorShift(vec4 packedValue0To255_4) {
    return ((vec3(((4.0 * packedValue0To255_4.x) + floor((packedValue0To255_4.y / 64.0))), ((1024.0 * fract((packedValue0To255_4.y / 64.0))) + floor((packedValue0To255_4.z / 16.0))), ((1024.0 * fract((packedValue0To255_4.z / 16.0))) + (packedValue0To255_4.w / 4.0))) / vec3(511.0)) - vec3(1.0));
}

vec4 convertOklabToLinearSrgb(vec4 oklabUnpremul) {
    vec3 lab = oklabUnpremul.xyz;
    vec3 lms_cbrt = vec3(dot(lab, vec3(1.0, 0.39633778, 0.21580376)), dot(lab, vec3(1.0, -0.105561346, -0.06385417)), dot(lab, vec3(1.0, -0.08948418, -1.2914855)));
    vec3 lms = ((lms_cbrt * lms_cbrt) * lms_cbrt);
    return vec4(dot(lms, vec3(4.0767417, -3.3077116, 0.23096994)), dot(lms, vec3(-1.268438, 2.6097574, -0.34131938)), dot(lms, vec3(-0.0041960864, -0.7034186, 1.7076147)), oklabUnpremul.w);
}

vec4 applyHCLAndOpacityShift(vec3 hclShift_1, float opacityShift_2, vec4 oklabUnpremul_1) {
    float L = 0.0;
    vec2 ab = vec2(0.0);
    L = oklabUnpremul_1.x;
    ab = oklabUnpremul_1.yz;
    float hueOffsetRadians = (hclShift_1.x * 6.2831855);
    float hueOffsetSin = sin(hueOffsetRadians);
    float hueOffsetCos = cos(hueOffsetRadians);
    float chromaMultiplier = (hclShift_1.y + 1.0);
    float lightnessOffset = hclShift_1.z;
    vec2 _e20 = ab;
    ab = (mat2x2(vec2(hueOffsetCos, hueOffsetSin), vec2(-(hueOffsetSin), hueOffsetCos)) * _e20);
    vec2 _e22 = ab;
    ab = (_e22 * chromaMultiplier);
    float _e24 = L;
    L = (_e24 + lightnessOffset);
    float _e26 = L;
    vec2 _e27 = ab;
    float _e29 = applyOpacityShift(opacityShift_2, oklabUnpremul_1.w);
    return vec4(_e26, _e27, _e29);
}

vec2 decodeMargins(vec2 labels) {
    return (0.031746034 * max((abs(labels) - vec2(1.0)), vec2(0.0)));
}

vec2 orthogonal(vec2 v) {
    return vec2(-(v.y), v.x);
}

float targetAntialiasingPixelOutset(float widthInPixels) {
    return mix(0.5, 0.707107, clamp((2.0 * (widthInPixels - 0.5)), 0.0, 1.0));
}

vec2 calculateAntialiasingAndPositionOutset(vec3 sideDerivativeAndLabel_1, vec3 forwardDerivativeAndLabel_1, mat2x2 objectToCanvasLinearComponent, inout vec2 pixelsPerDimension, inout vec4 normalizedToEdgeLRFB, inout vec4 outsetPixelsLRFB) {
    vec2 outsetPixels = vec2(0.0);
    vec2 sideDerivative = sideDerivativeAndLabel_1.xy;
    vec2 forwardDerivative = forwardDerivativeAndLabel_1.xy;
    vec2 _e16 = orthogonal(sideDerivative);
    vec2 _e19 = orthogonal(forwardDerivative);
    pixelsPerDimension = ((abs(determinant(objectToCanvasLinearComponent)) * vec2(dot(sideDerivative, sideDerivative), dot(forwardDerivative, forwardDerivative))) / max(vec2(1e-6), vec2(length((objectToCanvasLinearComponent * _e16)), length((objectToCanvasLinearComponent * _e19)))));
    vec2 labels_1 = vec2(sideDerivativeAndLabel_1.z, forwardDerivativeAndLabel_1.z);
    normalizedToEdgeLRFB = vec4(float((labels_1.x > -0.005)), float((labels_1.x < 0.005)), float((labels_1.y > -0.005)), float((labels_1.y < 0.005)));
    float _e46 = pixelsPerDimension.x;
    float _e47 = targetAntialiasingPixelOutset(_e46);
    vec2 _e50 = pixelsPerDimension;
    vec2 clampedPixels = max(vec2(1e-6), _e50);
    vec2 _e53 = decodeMargins(labels_1);
    outsetPixels = min(vec2(_e47), (_e53 * clampedPixels));
    float _e59 = outsetPixels.x;
    float _e61 = pixelsPerDimension.x;
    outsetPixels.x = mix(_e47, _e59, clamp(((4.0 * _e61) - 1.0), 0.0, 1.0));
    vec4 _e70 = normalizedToEdgeLRFB;
    vec4 fromEdge = (vec4(1.0) - _e70);
    vec2 _e72 = outsetPixels;
    outsetPixelsLRFB = (fromEdge * _e72.xxyy);
    vec2 _e75 = outsetPixels;
    vec2 outsets = (_e75 / clampedPixels);
    vec2 sideOutset = ((sign(labels_1.x) * outsets.x) * sideDerivative);
    vec2 forwardOutset = ((sign(labels_1.y) * outsets.y) * forwardDerivative);
    float commonForwardMagnitude = clamp((dot(sideOutset, forwardOutset) / max(1e-6, dot(forwardOutset, forwardOutset))), 0.0, 1.0);
    return (sideOutset + ((1.0 - commonForwardMagnitude) * forwardOutset));
}

VertexOut finalizeVertexOut(vec2 posIn, float opacityShift_3, vec3 sideDerivativeAndLabel_2, vec3 forwardDerivativeAndLabel_2, vec3 hclShift_2, vec2 surfaceUV_1, float particleAnimationOffset_1, bool hclShiftEnabled, bool aaEnabled) {
    VertexOut out_ = VertexOut(vec4(0.0), vec4(0.0), vec4(0.0), vec3(0.0), vec4(0.0), vec4(0.0));
    vec2 pos_1 = vec2(0.0);
    vec2 pixelsPerDimension_1 = vec2(0.0, 0.0);
    vec4 normalizedToEdgeLRFB_1 = vec4(0.0, 0.0, 0.0, 0.0);
    vec4 outsetPixelsLRFB_1 = vec4(0.0, 0.0, 0.0, 0.0);
    pos_1 = posIn;
    if (aaEnabled) {
        vec4 _e29 = _group_0_binding_0_vs.objectToCanvasLinear;
        vec4 _e33 = _group_0_binding_0_vs.objectToCanvasLinear;
        mat2x2 objectToCanvasLinearComponent_1 = mat2x2(_e29.xy, _e33.zw);
        vec2 _e36 = pos_1;
        vec2 _e37 = calculateAntialiasingAndPositionOutset(sideDerivativeAndLabel_2, forwardDerivativeAndLabel_2, objectToCanvasLinearComponent_1, pixelsPerDimension_1, normalizedToEdgeLRFB_1, outsetPixelsLRFB_1);
        pos_1 = (_e36 + _e37);
    }
    vec2 _e40 = pixelsPerDimension_1;
    out_.aaPixelsPerDimensionAndAnimOffset = vec3(_e40, particleAnimationOffset_1);
    vec4 _e43 = normalizedToEdgeLRFB_1;
    out_.aaNormalizedToEdgeLRFB = _e43;
    vec4 _e45 = outsetPixelsLRFB_1;
    out_.aaOutsetPixelsLRFB = _e45;
    vec2 _e47 = pos_1;
    out_.positionInStrokeCoordsAndSurfaceUV = vec4(_e47, surfaceUV_1);
    mat4x4 _e52 = _group_0_binding_0_vs.objectToNdcTransform;
    vec2 _e53 = pos_1;
    out_.position = (_e52 * vec4(_e53, 0.0, 1.0));
    if (hclShiftEnabled) {
        vec4 _e61 = _group_0_binding_0_vs.colorOklab;
        vec4 _e62 = applyHCLAndOpacityShift(hclShift_2, opacityShift_3, _e61);
        out_.color = _e62;
    } else {
        vec4 _e65 = _group_0_binding_0_vs.colorOklab;
        vec4 _e66 = convertOklabToLinearSrgb(_e65);
        vec3 linearRgb = _e66.xyz;
        float _e72 = _group_0_binding_0_vs.colorOklab.w;
        float _e73 = applyOpacityShift(opacityShift_3, _e72);
        out_.color = vec4(linearRgb, _e73);
    }
    VertexOut _e75 = out_;
    return _e75;
}

void main() {
    GlVertexIn in_ = GlVertexIn(_p2vs_location0, _p2vs_location1, _p2vs_location2, _p2vs_location3, _p2vs_location4);
    bool local = false;
    vec2 pos = vec2(0.0, 0.0);
    float opacityShift = 0.0;
    vec3 sideDerivativeAndLabel = vec3(0.0, 0.0, 0.0);
    vec3 forwardDerivativeAndLabel = vec3(0.0, 0.0, 0.0);
    vec3 hclShift = vec3(0.0, 0.0, 0.0);
    vec2 surfaceUV = vec2(0.0, 0.0);
    float particleAnimationOffset = 0.0;
    int _e3 = _group_0_binding_0_vs.vertexStride;
    bool isPackedVertexData = (_e3 > 0);
    int _e8 = _group_0_binding_0_vs.sideDerivativeAndLabelOffset;
    if ((_e8 >= 0)) {
        int _e15 = _group_0_binding_0_vs.forwardDerivativeAndLabelOffset;
        local = (_e15 >= 0);
    } else {
        local = false;
    }
    bool aaEnabled_1 = local;
    int _e22 = _group_0_binding_0_vs.surfaceUvAndPaintAnimationOffsetOffset;
    bool surfaceUvEnabled = (_e22 >= 0);
    int _e27 = _group_0_binding_0_vs.hclShiftOffset;
    bool hclShiftEnabled_1 = (_e27 >= 0);
    if (isPackedVertexData) {
        vec4 _e59 = _group_0_binding_0_vs.positionUnpackingTransform;
        vec3 _e61 = unpackPositionAndOpacityShift(_e59, in_.positionAndOpacityShift);
        pos = _e61.xy;
        opacityShift = _e61.z;
        if (aaEnabled_1) {
            vec4 _e66 = _group_0_binding_0_vs.sideDerivativeUnpackingTransform;
            vec3 _e68 = unpackDerivativeAndLabel(_e66, in_.sideDerivativeAndLabel);
            sideDerivativeAndLabel = _e68;
            vec4 _e71 = _group_0_binding_0_vs.forwardDerivativeUnpackingTransform;
            vec3 _e73 = unpackDerivativeAndLabel(_e71, in_.forwardDerivativeAndLabel);
            forwardDerivativeAndLabel = _e73;
        }
        if (hclShiftEnabled_1) {
            vec3 _e75 = unpackHCLColorShift(in_.hclShift);
            hclShift = _e75;
        }
        if (surfaceUvEnabled) {
            vec3 _e77 = unpackSurfaceUvAndPaintAnimationOffset(in_.surfaceUvAndPaintAnimationOffset);
            surfaceUV = _e77.xy;
            particleAnimationOffset = _e77.z;
        }
    } else {
        pos = in_.positionAndOpacityShift.xy;
        opacityShift = in_.positionAndOpacityShift.z;
        if (aaEnabled_1) {
            sideDerivativeAndLabel = in_.sideDerivativeAndLabel.xyz;
            forwardDerivativeAndLabel = in_.forwardDerivativeAndLabel.xyz;
        }
        if (surfaceUvEnabled) {
            surfaceUV = in_.surfaceUvAndPaintAnimationOffset.xy;
            particleAnimationOffset = in_.surfaceUvAndPaintAnimationOffset.z;
        }
        if (hclShiftEnabled_1) {
            hclShift = in_.hclShift.xyz;
        }
    }
    vec2 _e94 = pos;
    float _e95 = opacityShift;
    vec3 _e96 = sideDerivativeAndLabel;
    vec3 _e97 = forwardDerivativeAndLabel;
    vec3 _e98 = hclShift;
    vec2 _e99 = surfaceUV;
    float _e100 = particleAnimationOffset;
    VertexOut _e101 = finalizeVertexOut(_e94, _e95, _e96, _e97, _e98, _e99, _e100, hclShiftEnabled_1, aaEnabled_1);
    gl_Position = _e101.position;
    _vs2fs_location0 = _e101.color;
    _vs2fs_location1 = _e101.positionInStrokeCoordsAndSurfaceUV;
    _vs2fs_location2 = _e101.aaPixelsPerDimensionAndAnimOffset;
    _vs2fs_location3 = _e101.aaNormalizedToEdgeLRFB;
    _vs2fs_location4 = _e101.aaOutsetPixelsLRFB;
    return;
}

