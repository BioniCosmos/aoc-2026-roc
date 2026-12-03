color_index : U8 -> U8
color_index = |c| match c {
    'r' => 0
    'o' => 1
    'y' => 2
    'g' => 3
    'b' => 4
    'v' => 5
    _ => crash "unreachable: invalid color `${Str.from_utf8_lossy([c])}` (${c.to_str()})"
}
steps_between_color_index : U8, U8 -> U16
steps_between_color_index = |from, to| if from == to 6 else ((to + 6 - from) % 6).to_u16()
steps_between_color = |from, to| steps_between_color_index(color_index(from), color_index(to))

calc_steps : Str -> U16
calc_steps = |input| input
    .iter_utf8()
    .fold((0, 'r'), |(steps, current), next| (steps + steps_between_color(current, next), next))
    .0
calc_max_steps = |input| {
    counts = input
        .iter_utf8()
        .fold(
            [0, 0, 0, 0, 0, 0],
            |acc, x| acc.update(color_index(x).to_u64(), |n| n + 1) |> unwrap,
        )
    [0, 5, 4, 3, 2, 1].fold((0, 0), |(acc, prev), current| {
        count = counts.get(current.to_u64()) |> unwrap
        if count == 0
            (acc, prev)
        else
            (acc + steps_between_color_index(prev, current) + 6 * (count - 1), current)
    }).0
}

unwrap = |result| match result { Ok(x) => x, Err(e) => crash Str.inspect(e) }

input = "vgovogorroggbbgoobovbrgbvggrbvoggbvorbvbvovvovorogbrvrvrogggogoggvggrgrrbgogbborbbgbbrbrorgvgrvgbggrrbrrvvggovogvgrborbobrbogovroogvggrgrorbrovrogroggbvgggbgoorrrbrvogvbvvoooogrvvvbbvggoroggrvbogrrvorvbrbovbgvborogrgrbgbggrrrrvvrrbgorgborbvgrvrrogrggrrggrbbbbvovrorrrrvbvorgrvogbvgoorbvggggrogobvbgvgvoogrgvoggbbvogogbrgggvbvovvvbvrogorvbrbrrrrvovggrrvogoggrovvgggggbrbbbvbvgbogobbvrgvobvbgvbbvvgorvgrgogoobgvrvbvggorrrogrrbgbvgooggggoogogbgrrvoorrvgvbrgorgggbgvgovrrvrbgvgrrrvgogrvrgobggvbrgbgrvoggggovogorovvvorrgrorvorbvvrrgbbrgbrggbvggbbrorggboggvrobvbrgoorgvgrrbrovgrgbrgrobbgvvgbbooogovogvgovrbrogvrrvoborggvrvrvvrrgvvggvgbvogggrvgoogvrgrvrroggbrgvgbgorbgorrgbbvgbbbgovrvvgorrbvgvbvovvoovvgvgggbooovrvrrrgogbbogbgogrbrbbgrvbbrbvbgvrbgobgrobgggggorgggrrgoggrgrgvrrbgbobggbvrbrbggrogrborvvvbrbbrogrrggrovgrgvovgvorrrogobgogrvogvrgrgvovrgvgrrrrgobgvrvrbbgrgoorgrgbggrrobbgborbogbbvrvobgbbggbggogorrgoovoggobgggvvovbrogggvbgogobobgvbgbgogrvvbrgvrgrgbovbogrobogbogoogorbrgbrrbrrgroogggrbbggrbbggvborgroogrvrgvovvvooobbggrogvobogvgobooogoooggrogooggvvborogrgbbooorgvgovb"
main! = |_| {
    dbg calc_steps(input)
    dbg calc_max_steps(input)
    Ok({})
}

expect calc_steps("obbvb") == 16
expect calc_steps("roygbv") == 11
expect calc_steps("vbgyor") == 30
expect calc_steps("vvvvvv") == 35

expect calc_max_steps("rybryb") == 32
expect calc_max_steps("vrvbvg") == 33
expect calc_max_steps("groovyyoyo") == 55
expect calc_max_steps("roygbvroygbvroygbv") == 103
