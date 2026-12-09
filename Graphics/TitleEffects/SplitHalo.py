# Splits a 176x95 or 176x96 indexed PNG into TitleHaloTop.png and TitleHaloBot.png (176x48 each).
# Usage:  python SplitHalo.py MyImage.png
# The image must be an indexed PNG (16 colours, colour 0 = transparent). A missing 96th row is added as transparent.
import sys
from PIL import Image
src = Image.open(sys.argv[1])
if src.mode != 'P':
    sys.exit("The image must be an indexed (palette) PNG with at most 16 colours.")
if src.width != 176 or src.height not in (95, 96):
    sys.exit("Expected 176x95 or 176x96, got %dx%d." % src.size)
full = Image.new('P', (176, 96), 0)
full.putpalette(src.getpalette())
full.paste(src, (0, 0))
full.crop((0, 0, 176, 48)).save('TitleHaloTop.png', bits=4, transparency=0)
full.crop((0, 48, 176, 96)).save('TitleHaloBot.png', bits=4, transparency=0)
print("Wrote TitleHaloTop.png and TitleHaloBot.png (same palette).")
