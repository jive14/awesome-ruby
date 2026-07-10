#!/usr/bin/env ruby
# frozen_string_literal: true

WIN_LINES = [
  [0, 1, 2], [3, 4, 5], [6, 7, 8], # rows
  [0, 3, 6], [1, 4, 7], [2, 5, 8], # columns
  [0, 4, 8], [2, 4, 6]             # diagonals
].freeze

class Board
  def initialize
    @cells = Array.new(9) { |i| (i + 1).to_s }
  end

  def render
    rows = @cells.each_slice(3).map { |row| row.join(' | ') }
    puts
    puts rows.join("\n---------\n")
    puts
  end

  def place(cell_number, mark)
    @cells[cell_number - 1] = mark
  end

  def clear(cell_number)
    @cells[cell_number - 1] = cell_number.to_s
  end

  def valid_move?(cell_number)
    cell_number.between?(1, 9) && @cells[cell_number - 1] =~ /\d/
  end

  def available_moves
    (1..9).select { |cell_number| valid_move?(cell_number) }
  end

  def full?
    @cells.none? { |cell| cell =~ /\d/ }
  end

  def winner
    WIN_LINES.each do |line|
      marks = line.map { |i| @cells[i] }
      return marks.first if marks.uniq.size == 1 && marks.first =~ /[XO]/
    end
    nil
  end
end

# Unbeatable AI opponent via minimax search over the (tiny) game tree.
def minimax(board, mark, ai_mark, human_mark)
  return 1 if board.winner == ai_mark
  return -1 if board.winner == human_mark
  return 0 if board.full?

  scores = board.available_moves.map do |cell_number|
    board.place(cell_number, mark)
    score = minimax(board, mark == ai_mark ? human_mark : ai_mark, ai_mark, human_mark)
    board.clear(cell_number)
    score
  end

  mark == ai_mark ? scores.max : scores.min
end

def computer_move(board, ai_mark, human_mark)
  board.available_moves.max_by do |cell_number|
    board.place(cell_number, ai_mark)
    score = minimax(board, human_mark, ai_mark, human_mark)
    board.clear(cell_number)
    score
  end
end

def prompt_move(player, board)
  loop do
    print "Player #{player}, choose a cell (1-9): "
    input = gets
    return nil if input.nil?

    cell_number = input.strip.to_i
    return cell_number if board.valid_move?(cell_number)

    puts 'Invalid move, try again.'
  end
end

def choose_mode
  loop do
    print "Choose mode - (1) Two players  (2) Vs computer: "
    input = gets
    return nil if input.nil?

    case input.strip
    when '1' then return :two_players
    when '2' then return :vs_computer
    else puts 'Please enter 1 or 2.'
    end
  end
end

def play_game(vs_computer)
  board = Board.new
  players = %w[X O]
  turn = 0

  loop do
    board.render
    player = players[turn % 2]
    cell_number =
      if vs_computer && player == 'O'
        puts 'Computer is thinking...'
        computer_move(board, 'O', 'X')
      else
        prompt_move(player, board)
      end
    break if cell_number.nil?

    board.place(cell_number, player)

    if (winner = board.winner)
      board.render
      puts "Player #{winner} wins!"
      return
    elsif board.full?
      board.render
      puts "It's a draw!"
      return
    end

    turn += 1
  end
end

def play_again?
  print 'Play again? (y/n): '
  answer = gets
  answer && answer.strip.downcase.start_with?('y')
end

if __FILE__ == $PROGRAM_NAME
  mode = choose_mode
  if mode
    loop do
      play_game(mode == :vs_computer)
      break unless play_again?
    end
  end
  puts 'Thanks for playing!'
end
