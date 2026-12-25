#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

/// Port of Figma's "Water caustic" fill, the one behind the app icon, at its default intensity.
/// `tile` is the size in points of one repeat, whose edges join up. `phase` loops over 0...1.
[[ stitchable ]] half4 waterCaustic(float2 position, half4 color, float2 origin, float tile, float phase,
                                    half4 water, half4 strand) {
    const float tau = 6.28318530718;
    const float intensity = 0.0071495;
    float t = phase * tau + 23.0;
    float2 p = fract((position - origin) / tile + 0.5) * tau - 250.0;
    float2 i = p;
    float c = 1.0;

    for (int n = 1; n <= 5; n++) {
        float nt = t * float(n);
        i = p + float2(cos(nt - i.x) + sin(nt + i.y), sin(nt - i.y) + cos(nt + i.x));
        c += 1.0 / length(float2(p.x * intensity / sin(i.x + nt), p.y * intensity / cos(i.y + nt)));
    }

    c = 1.17 - pow(c / 5.0, 1.4);
    return mix(water, strand, half(saturate(pow(abs(c), 8.0))));
}
