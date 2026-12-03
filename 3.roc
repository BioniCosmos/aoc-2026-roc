app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

main! = |_| {
    input = Path.from_os_str("3.txt").read_utf8!()? |> to_list
    Stdout.line!(
        "grid-aligned = ${calc_grid_aligned(input).to_str()}, total = ${calc_total(input).to_str()}",
    )
}

calc_grid_aligned = |input| {
    var $total = 0.U32
    for side in 1..<input.len() {
        for i in 0..<input.len() {
            for j in 0..<input.len() {
                if has_square(input, side.to_i64_wrap(), 0, i.to_i64_wrap(), j.to_i64_wrap()) {
                    $total = $total + 1
                }
            }
        }
    }
    $total
}
calc_total = |input| {
    var $total = 0.U32
    for side in 1..<input.len() {
        for rotation in 0..<side {
            for i in 0..<input.len() {
                for j in 0..<input.len() {
                    if has_square(input,
                        side.to_i64_wrap(),
                        rotation.to_i64_wrap(),
                        i.to_i64_wrap(),
                        j.to_i64_wrap(),
                    ) {
                        $total = $total + 1
                    }
                }
            }
        }
    }
    $total
}
has_square = |square, side, rotation, i, j| {
    get = |row, column| {
        if row < 0 or column < 0 return Err(OutOfBounds)
        square.get(row.to_u64_wrap())?.get(column.to_u64_wrap())
    }
    match (
        get(i, j),
        get(i + rotation, j + side - rotation),
        get(i + side - rotation, j - rotation),
        get(i + side, j + side - 2 * rotation),
    ) {
        (Ok(True), Ok(True), Ok(True), Ok(True)) => True
        _ => False
    }
}
to_list = |input| input.split_on("\n").map(|row| row.to_utf8().map(|x| x == '#'))

expect
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    |> to_list |> calc_grid_aligned == 1
expect
    \\.#..#
    \\.....
    \\.....
    \\.#..#
    \\.....
    |> to_list |> calc_grid_aligned == 1
expect
    \\.....
    \\.....
    \\.##..
    \\.##..
    \\.....
    |> to_list |> calc_grid_aligned == 1
expect
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    |> to_list |> calc_grid_aligned == 1
expect
    \\#..#
    \\.##.
    \\.##.
    \\#..#
    |> to_list |> calc_grid_aligned == 2
expect
    \\#...#
    \\.....
    \\..#.#
    \\.....
    \\#.#.#
    |> to_list |> calc_grid_aligned == 2
expect
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
    |> to_list |> calc_grid_aligned == 2
expect
    \\.##..
    \\.##.#
    \\.....
    \\#.##.
    \\..##.
    |> to_list |> calc_grid_aligned == 2
expect
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
    |> to_list |> calc_grid_aligned == 5
expect
    \\#####
    \\#####
    \\#####
    \\#####
    \\#####
    |> to_list |> calc_grid_aligned == 30

expect
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    |> to_list |> calc_total == 1
expect
    \\.#...
    \\....#
    \\.....
    \\#....
    \\...#.
    |> to_list |> calc_total == 1
expect
    \\..#..
    \\.....
    \\#...#
    \\.....
    \\..#..
    |> to_list |> calc_total == 1
expect
    \\....#..
    \\.......
    \\#......
    \\.......
    \\......#
    \\.......
    \\..#....
    |> to_list |> calc_total == 1
expect
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    |> to_list |> calc_total == 6
expect
    \\..#....
    \\....#..
    \\.#....#
    \\...#...
    \\#....#.
    \\..#....
    \\....#..
    |> to_list |> calc_total == 6
expect
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    |> to_list |> calc_total == 5
expect
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    |> to_list |> calc_total == 196
