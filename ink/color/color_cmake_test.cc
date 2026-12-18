// Copyright 2024 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// CMake port of ink/color/color_test.cc.
// FuzzTest-only cases and helpers are omitted because this fork builds without
// FuzzTest.

#include "ink/color/color.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <limits>

#include "gmock/gmock.h"
#include "gtest/gtest.h"
#include "absl/hash/hash_testing.h"
#include "absl/strings/str_cat.h"
#include "absl/strings/str_format.h"
#include "ink/color/color_space.h"
#include "ink/color/type_matchers.h"

namespace ink {
namespace {

using Format = ::ink::Color::Format;
using ::testing::ContainsRegex;
using ::testing::Eq;
using ::testing::MatchesRegex;
using ::testing::Not;
using ::testing::StrEq;

constexpr float kNan = std::numeric_limits<float>::quiet_NaN();

constexpr Color::Format kAllFormats[] = {Format::kLinear, Format::kGammaEncoded,
                                         Format::kPremultipliedAlpha};
constexpr ColorSpace kAllColorSpaces[] = {ColorSpace::kSrgb,
                                          ColorSpace::kDisplayP3};

TEST(ColorTest, ColorSupportsAbslHash) {
  EXPECT_TRUE(absl::VerifyTypeImplementsAbslHashCorrectly({
      Color::Transparent(),
      Color::Black(),
      Color::Red(),
      Color::Green(),
      Color::Blue(),
      Color::FromFloat(1, 0.75, 0.5, 0.25, Color::Format::kGammaEncoded,
                       ColorSpace::kSrgb),
      Color::FromFloat(1, 0.75, 0.5, 0.25, Color::Format::kGammaEncoded,
                       ColorSpace::kDisplayP3),
  }));
}

TEST(ColorTest, FromFloatAllZerosAlwaysMeansTransparentBlack) {
  for (auto format : kAllFormats) {
    for (auto color_space : kAllColorSpaces) {
      EXPECT_THAT(Color::FromFloat(0.0f, 0.0f, 0.0f, 0.0f, format, color_space),
                  Eq(Color::FromFloat(0.0f, 0.0f, 0.0f, 0.0f, Format::kLinear,
                                      color_space)))
          << absl::StrFormat("for case %v %v", format, color_space);
    }
  }
}

TEST(ColorTest, FromFloatTreatsNanAlphaAsZero) {
  for (auto color_space : kAllColorSpaces) {
    EXPECT_THAT(
        Color::FromFloat(0.5, 0.4, 0.3, kNan, Format::kLinear, color_space)
            .AsFloat(Format::kLinear),
        RgbaFloatNear({0.5f, 0.4f, 0.3f, 0.0f}, kColorTestEps));
    EXPECT_THAT(Color::FromFloat(0.5, 0.4, 0.3, kNan, Format::kGammaEncoded,
                                 color_space)
                    .AsFloat(Format::kGammaEncoded),
                RgbaFloatNear({0.5f, 0.4f, 0.3f, 0.0f}, kColorTestEps));
    // For premultiplied alpha=0, all color channels must be zero too.
    EXPECT_THAT(Color::FromFloat(0.0, 0.0, 0.0, kNan,
                                 Format::kPremultipliedAlpha, color_space)
                    .AsFloat(Format::kPremultipliedAlpha),
                RgbaFloatNear({0.0f, 0.0f, 0.0f, 0.0f}, kColorTestEps));
  }
}

// GoogleTest's Windows death-test regex engine (simple regex) does not support
// character classes like [Pp]; match the literal text emitted by Abseil.
TEST(ColorDeathTest, FromFloatAlphaZeroPremultipliedNonZeroColorsDies) {
  EXPECT_DEATH_IF_SUPPORTED(
      Color::FromFloat(0.0f, 0.4f, 0.0f, 0.0f, Format::kPremultipliedAlpha),
      "Premultiplied.*alpha=0.*RGB=0");
}

TEST(ColorDeathTest, FromFloatAlphaNegativePremultipliedNonZeroColorsDies) {
  EXPECT_DEATH_IF_SUPPORTED(
      Color::FromFloat(0.0f, 0.4f, 0.0f, -0.5f, Format::kPremultipliedAlpha),
      "Premultiplied.*alpha=0.*RGB=0");
}

TEST(ColorDeathTest, FromFloatAlphaNanPremultipliedNonZeroColorsDies) {
  EXPECT_DEATH_IF_SUPPORTED(
      Color::FromFloat(0.0f, 0.4f, 0.0f, kNan, Format::kPremultipliedAlpha),
      "Premultiplied.*alpha=0.*RGB=0");
}

TEST(ColorTest, WithAlphaFloatClamps) {
  EXPECT_EQ(Color::Red().WithAlphaFloat(0.5).GetAlphaFloat(), 0.5);
  EXPECT_EQ(Color::Red().WithAlphaFloat(1.5).GetAlphaFloat(), 1.0);
  EXPECT_EQ(Color::Red().WithAlphaFloat(-.5).GetAlphaFloat(), 0.0);
  EXPECT_EQ(Color::Red().WithAlphaFloat(kNan).GetAlphaFloat(), 0.0);
}

TEST(ColorTest, FromUint8AllZerosAlwaysMeansTransparentBlack) {
  for (auto format : kAllFormats) {
    for (auto color_space : kAllColorSpaces) {
      EXPECT_THAT(
          Color::FromUint8(0, 0, 0, 0, format, color_space),
          Eq(Color::FromUint8(0, 0, 0, 0, Format::kLinear, color_space)))
          << absl::StrFormat("for case %v %v", format, color_space);
    }
  }
}

TEST(ColorDeathTest, FromUint8AlphaZeroPremultipliedNonZeroColorsDies) {
  EXPECT_DEATH_IF_SUPPORTED(
      Color::FromUint8(0, 27, 0, 0, Format::kPremultipliedAlpha),
      "Premultiplied.*alpha=0.*RGB=0");
}

TEST(ColorTest, AsUint8Rounds) {
  const Color c =
      Color::FromFloat(127.0f / 255.0f, 135.5f / 255.0f, 254.49f / 255.0f,
                       200.5f / 255.0f, Format::kLinear);
  EXPECT_THAT(c.AsUint8(Format::kLinear), RgbaUint8Eq({127, 136, 254, 201}));
}

TEST(ColorTest, FromPackedUint32RGBAAllZerosAlwaysMeansTransparentBlack) {
  for (auto format : kAllFormats) {
    for (auto color_space : kAllColorSpaces) {
      EXPECT_THAT(
          Color::FromPackedUint32RGBA(0x0, format, color_space),
          Eq(Color::FromPackedUint32RGBA(0x0, Format::kLinear, color_space)))
          << absl::StrFormat("for case %v %v", format, color_space);
    }
  }
}

TEST(ColorDeathTest,
     FromPackedUint32RGBAAlphaZeroPremultipliedNonZeroColorsDies) {
  EXPECT_DEATH_IF_SUPPORTED(
      Color::FromPackedUint32RGBA(0x1a2b3c00, Format::kPremultipliedAlpha),
      "Premultiplied.*alpha=0.*RGB=0");
}

TEST(ColorTest, PredefinedColorsDoNotCrash) {
  Color test_color;
  test_color = Color::Black();
  test_color = Color::Gray();
  test_color = Color::White();
  test_color = Color::Transparent();
  test_color = Color::Red();
  test_color = Color::Orange();
  test_color = Color::Yellow();
  test_color = Color::Green();
  test_color = Color::Cyan();
  test_color = Color::Blue();
  test_color = Color::LightBlue();
  test_color = Color::Purple();
  test_color = Color::Magenta();
  test_color = Color::GoogleBlue();
  test_color = Color::GoogleRed();
  test_color = Color::GoogleYellow();
  test_color = Color::GoogleGreen();
  test_color = Color::GoogleGray();
  test_color = Color::GoogleOrange();
  test_color = Color::GooglePink();
  test_color = Color::GooglePurple();
  test_color = Color::GoogleCyan();
  test_color = Color::DefaultDocumentBackground();
}

TEST(ColorTest, ColorsInDifferentColorSpacesAreNotEqual) {
  Color in_srgb = Color::FromUint8(0, 0, 0, 255);
  ASSERT_EQ(in_srgb.GetColorSpace(), ColorSpace::kSrgb);
  Color in_p3 = in_srgb.InColorSpace(ColorSpace::kDisplayP3);
  EXPECT_THAT(in_srgb.AsFloat(Format::kLinear),
              RgbaFloatEq({0.0f, 0.0f, 0.0f, 1.0f}));
  EXPECT_THAT(in_p3.AsFloat(Format::kLinear),
              RgbaFloatEq({0.0f, 0.0f, 0.0f, 1.0f}));
  EXPECT_NE(in_srgb, in_p3);
  EXPECT_NE(in_p3, in_srgb);
}

TEST(ColorTest, NearlyEqualsRejectsDifferentColors) {
  const Color lhs = Color::FromFloat(0.7, 0.6, 0.5, 0.4, Format::kLinear);
  const Color rhs = Color::FromFloat(0.7, 0.61, 0.5, 0.4, Format::kLinear);
  EXPECT_THAT(lhs, Not(ColorNear(rhs)));
}

TEST(ColorTest, IsInGamutIsFalseForOutOfGamutColors) {
  EXPECT_FALSE(Color::FromFloat(0.5, 1.1, 0.4, 0.5).IsInGamut());
  EXPECT_FALSE(Color::FromFloat(0.5, -0.1, 0.4, 0.5).IsInGamut());
}

TEST(ColorTest, IsNearlyInGamutIsFalseForOutOfGamutColors) {
  EXPECT_FALSE(Color::FromFloat(0.5, 1.1, 0.4, 0.5).IsNearlyInGamut());
  EXPECT_FALSE(Color::FromFloat(0.5, -0.1, 0.4, 0.5).IsNearlyInGamut());
}

TEST(ColorTest, IsNearlyInGamutAcceptsSlightlyOutOfGamutColors) {
  EXPECT_TRUE(
      Color::FromFloat(1.000005f, -0.000005f, 0.0f, 1.0f, Format::kLinear)
          .IsNearlyInGamut());
}

TEST(ColorTest, ClampToGamut) {
  EXPECT_EQ(Color::FromFloat(1.8f, -0.000005f, -2.5f, 1.0f, Format::kLinear)
                .ClampedToGamut(),
            Color::FromFloat(1.0f, 0.0f, 0.0f, 1.0f, Format::kLinear));
}

TEST(ColorTest, ScaleToGamut) {
  const Color actual_2 =
      Color::FromFloat(0.5f, 2.5f, 0.75f, 0.3f, Format::kLinear)
          .ScaledToGamut();
  const Color expected_2 =
      Color::FromFloat(0.2f, 1.0f, 0.3f, 0.3f, Format::kLinear);
  EXPECT_THAT(actual_2, ColorNear(expected_2));
}

TEST(ColorTest, ScaleToGamutWithInfinity) {
  constexpr float kInf = std::numeric_limits<float>::infinity();
  EXPECT_EQ(Color::FromFloat(kInf, 0.5f, -kInf, 0.3f, Format::kLinear)
                .ScaledToGamut(),
            Color::FromFloat(1.0f, 0.0f, 0.0f, 0.3f, Format::kLinear));
  EXPECT_EQ(
      Color::FromFloat(kInf, kInf, 0.5f, 0.3f, Format::kLinear).ScaledToGamut(),
      Color::FromFloat(1.0f, 1.0f, 0.0f, 0.3f, Format::kLinear));
}

TEST(ColorTest, Stringify) {
  EXPECT_THAT(
      absl::StrCat(
          Color::FromFloat(0.6, 0.4, 0.7, 0.8, Color::Format::kLinear)),
      ContainsRegex(R"regex(Color.*0\.6.*0\.4.*0\.7.*0\.8.*sRGB)regex"));
}

TEST(ColorTest, AsOklab) {
  EXPECT_THAT(Color::Black().AsOklab(),
              OklabFloatNear({0.0f, 0.0f, 0.0f, 1.0f}, 1e-6));
  EXPECT_THAT(Color::White().AsOklab(),
              OklabFloatNear({1.0f, 0.0f, 0.0f, 1.0f}, 1e-6));
  EXPECT_THAT(Color::Red().AsOklab(),
              OklabFloatNear({0.627955f, 0.224863f, 0.125846f, 1.0f}, 1e-6));
  EXPECT_THAT(Color::GoogleBlue().AsOklab(),
              OklabFloatNear({0.630386f, -0.031398f, -0.177268f, 1.0f}, 1e-6));
}

TEST(ColorTest, FromOklab) {
  EXPECT_THAT(Color::FromOklab({0.0f, 0.0f, 0.0f, 1.0f}, ColorSpace::kSrgb),
              ColorNear(Color::Black()));
  EXPECT_THAT(Color::FromOklab({1.0f, 0.0f, 0.0f, 1.0f}, ColorSpace::kSrgb),
              ColorNear(Color::White()));
  EXPECT_THAT(Color::FromOklab({0.627955f, 0.224863f, 0.125846f, 1.0f},
                               ColorSpace::kSrgb),
              ColorNear(Color::Red()));
  EXPECT_THAT(Color::FromOklab({0.630386f, -0.031398f, -0.177268f, 1.0f},
                               ColorSpace::kSrgb),
              ColorNear(Color::GoogleBlue()));
}

TEST(FormatTest, Stringify) {
  EXPECT_THAT(absl::StrCat(Color::Format::kLinear), StrEq("kLinear"));
  EXPECT_THAT(absl::StrCat(Color::Format::kGammaEncoded),
              StrEq("kGammaEncoded"));
  EXPECT_THAT(absl::StrCat(Color::Format::kPremultipliedAlpha),
              StrEq("kPremultipliedAlpha"));
  EXPECT_THAT(absl::StrCat(static_cast<Color::Format>(-1)),
              ContainsRegex("unknown"));
}

TEST(RgbaFloatTest, Stringify) {
  EXPECT_THAT(absl::StrCat(Color::RgbaFloat{0.5, 0.75, -0.25, 1.25}),
              MatchesRegex(
                  R"regex(RgbaFloat\{0\.50* 0\.750* -0\.250* 1\.250*\})regex"));
}

TEST(RgbaUint8Test, Stringify) {
  EXPECT_THAT(absl::StrCat(Color::RgbaUint8{0, 28, 197, 255}),
              StrEq("RgbaUint8{0 28 197 255}"));
}

TEST(OklabFloatTest, Stringify) {
  EXPECT_THAT(
      absl::StrCat(Color::OklabFloat{0.5, 0.75, -0.25, 1.25}),
      MatchesRegex(
          R"regex(OklabFloat\{0\.50* 0\.750* -0\.250* 1\.250*\})regex"));
}

}  // namespace
}  // namespace ink
