function draw.SimpleTextShadow(text, font, x, y, color, xAlign, yAlign, distance)
    distance = distance or 4
    draw.SimpleText(text, font, x + distance, y + distance, Color(0, 0, 0, 150), xAlign, yAlign)
    draw.SimpleText(text, font, x, y, color, xAlign, yAlign)
end