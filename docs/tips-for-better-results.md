# Tips for better results

Tesseract is excellent with clean printed text and struggles with blur, shadows and handwriting.
Most bad results come from the photo, not the engine.

## Take a good picture

- **Light it evenly.** Daylight from a window works well. Avoid your own shadow over the page and
  the glare spot from a flash on glossy paper.
- **Fill the frame.** Get close enough that the page fills most of the screen. Small text needs
  pixels.
- **Keep it flat.** Press books open, smooth out folded receipts.
- **Hold still.** Let auto-capture take the picture; it waits until the page stops moving.
- **Contrast helps.** A dark table under white paper makes edge detection more reliable.

## In the editor

- **Check the corners.** If the outline cuts off text, drag the corners out a little.
- **Try Enhanced or Black & white.** Both remove shading and make the letters stand out. Original
  is best for photos with coloured text on a coloured background.
- **Rotate if needed.** Upside-down and sideways pages are fixed automatically, but a quick
  rotate never hurts.

## Pick the right settings

- **Select the languages on the page, and only those.** The wrong language is the most common
  cause of garbled text. Bangla text read with English gives nonsense.
- **Choose a layout** when the result comes out in the wrong order:

  | Layout | Use it for |
  |---|---|
  | Automatic layout | Most pages (default) |
  | Single column | Letters, book pages, articles |
  | Single block | A paragraph or a label |
  | Sparse text | Receipts, forms, signs: scattered text with no clear order |
  | Single line | One line, like a serial number or a heading |

- **Upgrade the model.** If a language still misses words, download its Standard or Best model in
  [Languages](languages.md) and recognise again.

## Check the result

Open **Image** and turn on **Show word boxes**. Words in red were read with low confidence, so
those are the ones to proofread. If whole lines are missing, the crop or the layout is usually
the cause.

## What doesn't work well

- **Handwriting.** Tesseract is trained on print.
- **Very stylised fonts**, like logos, decorative headings and text on curved surfaces.
- **Very small text in a far-away photo.** Move closer instead of zooming.
