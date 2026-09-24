/**
 * The result box: the one place that draws the box a card's body fills
 * (`┌─┐ │ │ └─ label ──┘`).
 *
 * The bash box, the codegraph boxes and the diff viewer each used to hand-draw
 * the same frame. A body now hands the box its content and the box owns the
 * geometry: borders, width fitting, the bottom state label, the optional top
 * stats. What stays with the caller is the content: the rows, the label text,
 * and the colour the frame takes (the state the box reports).
 *
 * Frame rules, kept in one place:
 *
 * - The left border and the top/bottom edges take the `border` colour; the
 *   right border stays dim, so a row's state colour reads on the left edge only.
 * - The bottom edge carries the state label (`└─ exit 0 · 1.2s ──┘`), the top
 *   edge the stats (`┌─ write.ts ──┐`) when the column fits them.
 * - `edge` and `top` are plain text (no SGR): the box paints them.
 * - A column narrower than four cannot hold borders: the rows and the label
 *   stand alone.
 */
import { visibleWidth } from "@earendil-works/pi-tui";
import { fitLine, padLine } from "./text.js";

/** The subset of the host theme the box paints with. */
export type BoxTheme = {
  fg(color: string, text: string): string;
};

export type BoxInput = {
  /** Width of the column the box fills (the Frame's result column). */
  width: number;
  theme: BoxTheme;
  /** Content rows, colored by the caller; the box frames them. */
  rows: string[];
  /** Frame colour: the state the box reports (accent running, error failed). */
  border: string;
  /** Bottom state label, e.g. `exit 0 · 1.2s`. Plain text. */
  edge?: string;
  /** Top stats, e.g. the file path. Plain text. */
  top?: string;
};

/** Draw one result box: every border and fit decision lives here. */
export function drawBox(input: BoxInput): string[] {
  const { theme, rows, border, edge, top } = input;
  const width = Math.max(1, input.width);
  const fit = (line: string) => fitLine(line, width, "", 0);
  const paint = (text: string) => theme.fg(border, text);

  // Too narrow for borders: the rows and the label stand alone.
  if (width < 4) {
    return [
      ...rows.map((row) => fit(row)),
      ...(edge === undefined ? [] : [fit(paint(`└─ ${edge}`))]),
    ];
  }

  const inner = Math.max(1, width - 2);
  /** Dashes from a painted head to the closing corner. */
  const closing = (head: string, corner: string) =>
    paint(
      `${"─".repeat(Math.max(0, width - visibleWidth(head) - 1))}${corner}`,
    );

  const topRow =
    top === undefined || width < 10
      ? paint(`┌${"─".repeat(inner)}┐`)
      : `${paint("┌─")} ${top} ${closing(`┌─ ${top} `, "┐")}`;

  const framed = rows.map(
    (row) => `${paint("│")}${padLine(row, inner, "")}${theme.fg("dim", "│")}`,
  );

  const bottomRow =
    edge === undefined
      ? paint(`└${"─".repeat(inner)}┘`)
      : `${paint(`└─ ${edge} `)}${closing(`└─ ${edge} `, "┘")}`;

  return [topRow, ...framed, bottomRow].map(fit);
}
