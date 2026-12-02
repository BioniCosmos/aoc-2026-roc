map : Dict(U8, Dict(U8, U16))
map = Dict.from_list([
    ('r', Dict.from_list([('r', 6), ('o', 1), ('y', 2), ('g', 3), ('b', 4), ('v', 5)])),
    ('o', Dict.from_list([('r', 5), ('o', 6), ('y', 1), ('g', 2), ('b', 3), ('v', 4)])),
    ('y', Dict.from_list([('r', 4), ('o', 5), ('y', 6), ('g', 1), ('b', 2), ('v', 3)])),
    ('g', Dict.from_list([('r', 3), ('o', 4), ('y', 5), ('g', 6), ('b', 1), ('v', 2)])),
    ('b', Dict.from_list([('r', 2), ('o', 3), ('y', 4), ('g', 5), ('b', 6), ('v', 1)])),
    ('v', Dict.from_list([('r', 1), ('o', 2), ('y', 3), ('g', 4), ('b', 5), ('v', 6)])),
])
get = |from, to| map.get(from) |> unwrap .get(to) |> unwrap

calc_steps : Str -> U16
calc_steps = |input| input
    .to_utf8()
    .fold((0, 'r'), |(steps, current), next| (steps + get(current, next), next))
    .0
calc_max_steps : Str -> U16
calc_max_steps = |input| {
    var $xs = input.to_utf8()
    var $i = -1.I64
    var $result = 0
    while $i < as_i64($xs.len() - 1) {
        from = if $i < 0 'r' else at($xs, as_u64($i))
        i = as_u64($i + 1)
        (max_step, final_index) = $xs
            .drop_first(i)
            .fold_with_index((get(from, $xs |> at(i)), i), |(max, dest_index), x, j| {
                step = get(from, x)
                if step > max (step, i + j) else (max, dest_index)
            })
        $xs = $xs.swap(i, final_index) |> unwrap
        $result = $result + max_step
        $i = $i + 1
    }
    $result
}

unwrap = |result| match result { Ok(x) => x, Err(e) => crash Str.inspect(e) }
at : List(a), U64 -> a
at = |xs, i| xs.get(i) |> unwrap
as_u64 : I64 -> U64
as_u64 = |x| x.to_u64_try() |> unwrap
as_i64 : U64 -> I64
as_i64 = |x| x.to_i64_try() |> unwrap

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
