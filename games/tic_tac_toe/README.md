# Tic-Tac-Toe

A simple tic-tac-toe game for the terminal, playable hot-seat two-player or
against a computer opponent. Pure Ruby, no dependencies.

## Run

```sh
ruby tic_tac_toe.rb
```

Choose two-player or vs-computer mode at the prompt, then take turns entering
a number 1-9 to place your mark on the corresponding cell of the board. First
to get three in a row (horizontally, vertically, or diagonally) wins. In
vs-computer mode you play X and the computer plays O; the computer plays
optimally (via minimax), so the best you can do against it is a draw.
