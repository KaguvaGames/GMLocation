#!/bin/bash
# Runs extgen for GMLocation on the Mac mini (extgen lives there: ~/tools/extgen/extgen) and copies the generated
# files back. Usage (from the laptop, Git Bash): bash tools/extgen_on_mac.sh
# The repo is sent to ~/Github/GMLocation (without .git and build trees); only generated files come back.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PARENT="$(dirname "$ROOT")"
EXT=GMLocation/source/GMLocation_gml/extensions/GMLocation
(cd "$PARENT" && tar --exclude=.git --exclude=out -cf - GMLocation) | ssh macmini 'cd ~/Github && rm -rf GMLocation.new && mkdir GMLocation.new && tar xf - -C GMLocation.new && rm -rf GMLocation && mv GMLocation.new/GMLocation GMLocation && rmdir GMLocation.new && cd GMLocation/source/GMLocation_gml/extensions/GMLocation/source && ~/tools/extgen/extgen --config config.json 2>&1 | tail -1'
ssh macmini "cd ~/Github && tar -cf - $EXT/source/code_gen $EXT/source/CMakePresets.json $EXT/source/CMakeLists.txt $EXT/source/cmake $EXT/source/extgen.schema.json $EXT/GMLocation.yy $EXT/AndroidSource/Java/code_gen $EXT/injections GMLocation/source/GMLocation_gml/scripts/GMLocation_API GMLocation/source/GMLocation_gml/scripts/ExtensionCore_api GMLocation/docs/extgen_docs.js" | (cd "$PARENT" && tar xmf -)
echo "generated files copied back"
