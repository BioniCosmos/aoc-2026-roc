app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

main! = |_| {
    input = Path.from_os_str("4.txt").read_utf8!()?
    Stdout.line!("Part One: ${calc(input).to_str()}; Part Two: ${calc_one_line(input).to_str()}")
}

calc : Str -> U64
calc = |s| s.split_on("\n").map(|line| calc_line(line.to_utf8())).sum()
calc_one_line : Str -> U64
calc_one_line = |s| s.iter_utf8().drop_if(|x| x == '\n').collect() |> calc_line
calc_line : List(U8) -> U64
calc_line = |haystack| {
    var $needle = [haystack.get(0) ?? unreachable()]
    var $i = 1
    while $i < haystack.len() {
        if matching(haystack.drop_first($i), $needle) {
            break
        }
        $needle = $needle.append(haystack.get($i) ?? unreachable())
        $i = $i + 1
    }
    $needle.len()
}
matching : List(U8), List(U8) -> Bool
matching = |haystack, needle| {
    var $i = 0
    var $needle = needle
    while $i < haystack.len() {
        needle_idx = $i % needle.len()
        match (haystack.get($i), $needle.get(needle_idx)) {
            (Ok(x), Ok(y)) if x == y => {}
            (Ok('?'), Ok(_)) => {}
            (Ok(x), Ok('?')) => { $needle = $needle.set(needle_idx, x) ?? unreachable() }
            (Ok(_), Ok(_)) => return False
            _ => unreachable()
        }
        $i = $i + 1
    }
    True
}

unreachable = || crash "unreachable"

expect
    \\rgbrgbrgbr
    \\?rv
    \\o??v???y
    \\??bg?v??
    \\??b?????
    \\???
    |> calc == 16

expect
    \\rro??
    \\?g
    \\?g???
    \\??r?????
    \\??g?
    \\??
    \\yy?v?o
    \\???v
    \\b?g??
    \\?y??v?or
    \\????r?o
    \\??
    \\?????
    \\?r??v?r
    |> calc_one_line == 16
