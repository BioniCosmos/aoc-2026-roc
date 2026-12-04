app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

main! = |_| {
    input = Path.from_os_str("3.txt").read_utf8!()?
    Stdout.line!("${Map.parse(input) |> calc |> Str.inspect}")
}

Map := { grid: List(Bool), columns: U64, trees: List((U8, U8)) }.{
    parse : Str -> Map
    parse = |s| {
        rows = s.split_on("\n")
        {
            grid: rows.join_map(|row| row.to_utf8().map(|x| x == '#')),
            columns: rows.len(),
            trees: rows
                .map_with_index(
                    |row, i| row
                        .to_utf8()
                        .map_with_index(
                            |x, j| if x == '#' Ok((i.to_u8_wrap(), j.to_u8_wrap())) else Err({}),
                        )
                        .keep_oks(|x| x),
                )
                .join(),
        }
    }
    has_tree : Map, (U8, U8) -> Bool
    has_tree = |m, (x, y)| m.grid.get(x.to_u64() * m.columns + y.to_u64()) ?? False
}
calc : Map -> { total: U32, grid_aligned: U32 }
calc = |{ columns, trees, .. } as m| {
    var $total = 0
    var $grid_aligned = 0
    for (i, top_left) in trees.iter().with_index() {
        for top_right in trees.drop_first(i + 1) {
            if top_right.0 >= top_left.0 and top_right.1 > top_left.1 {
                a = top_right.0 - top_left.0
                b = top_right.1 - top_left.1
                if top_left.1 >= a and top_right.0 < columns.to_u8_wrap()-b {
                    bottom_left = (top_left.0 + b, top_left.1 - a)
                    bottom_right = (top_right.0 + b, top_right.1 - a)
                    if m.has_tree(bottom_left) and m.has_tree(bottom_right) {
                        $total = $total + 1
                        if a == 0 {
                            $grid_aligned = $grid_aligned + 1
                        }
                    }
                }
            }
        }
    }
    { total: $total, grid_aligned: $grid_aligned }
}

expect
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    |> Map.parse |> calc .grid_aligned == 1
expect
    \\.#..#
    \\.....
    \\.....
    \\.#..#
    \\.....
    |> Map.parse |> calc .grid_aligned == 1
expect
    \\.....
    \\.....
    \\.##..
    \\.##..
    \\.....
    |> Map.parse |> calc .grid_aligned == 1
expect
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    |> Map.parse |> calc .grid_aligned == 1
expect
    \\#..#
    \\.##.
    \\.##.
    \\#..#
    |> Map.parse |> calc .grid_aligned == 2
expect
    \\#...#
    \\.....
    \\..#.#
    \\.....
    \\#.#.#
    |> Map.parse |> calc .grid_aligned == 2
expect
    \\#...#..
    \\.......
    \\..#...#
    \\.......
    \\#...#..
    \\.......
    \\..#...#
    |> Map.parse |> calc .grid_aligned == 2
expect
    \\.##..
    \\.##.#
    \\.....
    \\#.##.
    \\..##.
    |> Map.parse |> calc .grid_aligned == 2
expect
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
    |> Map.parse |> calc .grid_aligned == 5
expect
    \\#####
    \\#####
    \\#####
    \\#####
    \\#####
    |> Map.parse |> calc .grid_aligned == 30

expect
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
    |> Map.parse |> calc .total == 1
expect
    \\.#...
    \\....#
    \\.....
    \\#....
    \\...#.
    |> Map.parse |> calc .total == 1
expect
    \\..#..
    \\.....
    \\#...#
    \\.....
    \\..#..
    |> Map.parse |> calc .total == 1
expect
    \\....#..
    \\.......
    \\#......
    \\.......
    \\......#
    \\.......
    \\..#....
    |> Map.parse |> calc .total == 1
expect
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    \\.......
    \\.......
    \\#..#..#
    |> Map.parse |> calc .total == 6
expect
    \\..#....
    \\....#..
    \\.#....#
    \\...#...
    \\#....#.
    \\..#....
    \\....#..
    |> Map.parse |> calc .total == 6
expect
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
    |> Map.parse |> calc .total == 5
expect
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    |> Map.parse |> calc .total == 196
