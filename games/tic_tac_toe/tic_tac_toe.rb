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

  def valid_move?(cell_number)
    cell_number.between?(1, 9) && @cells[cell_number - 1] =~ /\d/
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

def play_game
  board = Board.new
  players = %w[X O]
  turn = 0

  loop do
    board.render
    player = players[turn % 2]
    cell_number = prompt_move(player, board)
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
  loop do
    play_game
    break unless play_again?
  end
  puts 'Thanks for playing!'
end
