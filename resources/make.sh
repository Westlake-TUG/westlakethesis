#!/bin/sh
# Regenerate the Westlake artwork of the class.
#
# Needs: magick (ImageMagick 7), inkscape and mutool (MuPDF).
# The five files used by the class are written to ../media/; the two wordmarks
# are reference renders and are not tracked.

set -eu
cd "$(dirname "$0")"
mkdir -p ../media

# The stamp written into the PDFs: 2026-12-12 00:00:00 GMT+08:00 in the PDF
# date syntax, 22 columns — the width Inkscape writes, so that rewriting the
# date keeps every byte offset and the cross-reference table valid.  A fixed
# stamp is what makes two runs of this script leave the tree clean.
#
# The stamp is not deleted: the CreationDate sits before the cross-reference
# table, so dropping the line shifts every offset after it and the PDF no
# longer parses, while a stamp of another width does the same.  Both are
# checked below.
PdfDate=${PdfDate:-"D:20261212000000+08'00"}

stamp_pdf() {
  before=$(wc -c < "$1")
  perl -pi -e "s/D:\d{14}[+-]\d{2}'\d{2}/${PdfDate}/" "$1"
  [ "$(wc -c < "$1")" -eq "$before" ] ||
    {
      echo "make.sh: stamping $1 changed its length; the table would break" >&2
      exit 1
    }
  if mutool info "$1" 2>&1 | grep -qiE 'syntax error|repair'; then
    echo "make.sh: $1 no longer parses after stamping" >&2
    exit 1
  fi
}

# The backgrounds: a 10:16 slice from the top and a 16:10 one from the bottom.
magick westlake-paint.png -gravity North -chop "0x%[fx:h-round(w*10/16)]" \
  -resize 1814x1134 -strip ../media/westlake-paint-a.png
magick westlake-paint.png -gravity South -chop "0x%[fx:h-round(w*10/16)]" \
  -resize 907x567 -strip ../media/westlake-paint-b.png

# The logo and the two badges, shipped by the class.
for name in westlake-logo westlake-badge-en westlake-badge-cn; do
  inkscape "$name.svg" --export-type=pdf --export-filename="../media/$name.pdf"
  mutool clean -gggg "../media/$name.pdf" "../media/$name.pdf"
  stamp_pdf "../media/$name.pdf"
done

# The two wordmarks of the university, kept here.
for name in WESTLAKE UNIVERSITY; do
  inkscape "$name.svg" --export-type=pdf --export-filename="$name.pdf"
  mutool clean -gggg "$name.pdf" "$name.pdf"
  stamp_pdf "$name.pdf"
done
