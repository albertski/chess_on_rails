module ApplicationHelper
  WHITE_GLYPHS = { king: "♚", queen: "♛", rook: "♜", bishop: "♝", knight: "♞", pawn: "♟" }.freeze
  BLACK_GLYPHS = { king: "♚", queen: "♛", rook: "♜", bishop: "♝", knight: "♞", pawn: "♟" }.freeze

  def chess_piece_svg(piece)
    glyphs = piece.side == :white ? WHITE_GLYPHS : BLACK_GLYPHS
    symbol = glyphs[piece.function] || "?"
    content_tag(:span, symbol, class: "chess-piece__symbol", "aria-label": "#{piece.side} #{piece.function}")
  end
end
