app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

main! = |args| {
    xs = (args.get(1)? |> Path.from_os_str).read_utf8!()?.split_on("\n").map_try(U32.from_str)?
    var $occur = Dict.empty()
    for x in xs {
        $occur = $occur.update(x, |e| Ok((e ?? 0) + 1))
    }
    sort_fn = if args.get(0)? == "0" List.sort_by_reversed else List.sort_by
    $occur
        .to_list()
        |> sort_fn(|(_, n)| n)
        .take_first(3)
        .fold(1, |acc, (x, _)| acc * x)
        .to_str()
        |> Stdout.line!
}
