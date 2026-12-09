main! = |_| {
    dbg calc_with_max_times(real_buttons)
    dbg calc_with_max_value(real_buttons)
    Ok({})
}

append = |n| |x| x * 10 + n
mul = |n| |x| x * n
div = |n| |x| x / n
replace = |a, b| |x| x.to_str().replace_each(a, b) |> U64.from_str ?? crash "unreachable"
oct = |x| if x < 7 x else x % 8 + oct(x / 8) * 10
bksp = |x| x / 10
test_buttons = [append(9), mul(9), div(2), replace("1", "9"), oct, bksp]
real_buttons = [mul(7), mul(5), bksp, replace("1", "9"), replace("0", "2"), append(9), append(7), oct, div(2)]

calc_with_max_times : List(U64 -> U64) -> U64
calc_with_max_times = |buttons| {
    list_numbers = |numbers, seq| if seq.len() == 3
        numbers
    else
        buttons.fold(numbers, |xs, button| {
            next = seq.append(button)
            next.fold(0, |x, f| f(x)) |> xs.insert() |> list_numbers(next)
        })
    list_numbers(Set.single(0), []).iter().sum()
}
calc_with_max_value : List(U64 -> U64) -> U64
calc_with_max_value = |buttons| {
    list_numbers = |numbers, number| buttons.fold(numbers, |xs, button| {
        result = button(number)
        if result > 9999 or xs.contains(result) xs else xs.insert(result) |> list_numbers(result)
    })
    list_numbers(Set.single(0), 0).iter().sum()
}

expect calc_with_max_times(test_buttons) == 4268
expect calc_with_max_value(test_buttons) == 35332647
