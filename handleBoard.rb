require_relative 'parseFile'

class Piece
  include Enumerable

  Empty = 0
  KingW = 1
  QueenW = 2
  BishopW = 3
  KnightW = 4
  RookW = 5
  PawnW = 6
  KingB = 7
  QueenB = 8
  BishopB = 9
  KnightB = 10
  RookB = 11
  PawnB = 12

  def self.each
    constants.each { |piece| yield const_get(piece) }
  end
end

class Cell
  attr_reader :piece

  def initialize(piece)
    @piece = piece
  end
end

class Board
  attr_reader :cells

  def initialize(data)
    @cells = create_board(data)
  end

  def create_board(data)
    fen_chars = data.strip.each_char
    board = []

    fen_chars.each do |char|
      if char.match?(/\d/)
        char.to_i.times { board << Cell.new(Piece::Empty) }
      elsif char == '/'
        next
      else
        piece = char_to_piece(char)
        board << Cell.new(piece)
      end
    end

    board
  end

  def char_to_piece(char)
    piece_mapping = {
      'K' => Piece::KingW, 'Q' => Piece::QueenW, 'B' => Piece::BishopW,
      'N' => Piece::KnightW, 'R' => Piece::RookW, 'P' => Piece::PawnW,
      'k' => Piece::KingB, 'q' => Piece::QueenB, 'b' => Piece::BishopB,
      'n' => Piece::KnightB, 'r' => Piece::RookB, 'p' => Piece::PawnB,
    }

    piece_mapping.fetch(char, Piece::Empty)
  end

  def to_int_array
    @cells.map { |cell| cell.piece }
  end
end

def list_board(filename)
  game_boards = []

  parsed_data = parse_data(filename)
  parsed_data.each_with_index do |record, i|
    checkmate_status = (record['CHECKMATE'] == "True" ? true : false)
    fen_string = record['FEN']
    chess_board = Board.new(fen_string)
    game_boards << [checkmate_status, chess_board]
  end

  game_boards
end

# Accessing the list of tuples:
# boards_list.each do |checkmate_status, chess_board|
#   puts "Checkmate: #{checkmate_status}"
#   chess_board.cells.each { |cell| print "#{cell.piece} " }
#   puts
# end
