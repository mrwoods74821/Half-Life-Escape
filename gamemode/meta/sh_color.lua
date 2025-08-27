function ColorDim(color, factor)
    return Color(
        math.Clamp(color.r * factor, 0, 255),
        math.Clamp(color.g * factor, 0, 255),
        math.Clamp(color.b * factor, 0, 255),
        color.a
    )
end