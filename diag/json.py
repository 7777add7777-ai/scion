import json, random
random.seed(1)
rows = [{"type": "segment", "i": i, "glyph": chr(0xE0B0 + i % 16), "foreground": "#%06x" % random.randrange(1 << 24)} for i in range(84)]
open("theme.json", "w").write(json.dumps({"blocks": rows}, indent=2))
