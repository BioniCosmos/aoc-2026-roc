app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

main! = |_| {
    lights = Path.read_utf8!("6.txt")?.split_on("\n").map_try(|line| {
        parts = line.split_on("-")
        id = (parts.first()? |> U16.from_str)?
        neighbours = parts.get(1)?.split_on(",").map_try(|x| U16.from_str(x))? |> Set.from_list
        Ok((id, neighbours))
    })? |> Dict.from_list |> build_complete_connections

    # while $lights.len() != 1 {
    #     outer = $lights.iter().keep_if(|(_, neighbours)| neighbours.len() <= 3).map(|(id, _)| id) |> Set.from_iter
    #     $lights = $lights.drop_if(|(_, neighbours)| neighbours.len() <= 3).map(|_, neighbours| neighbours.difference(outer))
    # }

    zero = lights
        .iter()
        .keep_if(|(_, neighbours)| neighbours.len() == 2)
        .map(|(id, _)| id)
        |> List.from_iter
        .get(0)?
    zero_coords = (20, 26)
    var $id_to_coords = Dict.single(zero, zero_coords)
    var $coords_to_id = Dict.single(zero_coords, zero)

    {
        { id_to_coords, coords_to_id } =
            build_axis(lights, $id_to_coords, $coords_to_id, zero, Horizontal)
        $id_to_coords = id_to_coords
        $coords_to_id = coords_to_id
    }
    {
        { id_to_coords, coords_to_id } =
            build_axis(lights, $id_to_coords, $coords_to_id, zero, Vertical)
        $id_to_coords = id_to_coords
        $coords_to_id = coords_to_id
    }

    len = (lights.len().to_dec() |> Dec.sqrt |> Dec.to_u16_try)?
    for i in 1+zero_coords.0..<len+zero_coords.0 {
        for j in 1+zero_coords.1..<len+zero_coords.1 {
            left = $coords_to_id.get((i, j - 1))?
            up = $coords_to_id.get((i - 1, j))?
            current = find_common(lights, $id_to_coords, left, up)
            current_coords = (i, j)
            $id_to_coords = $id_to_coords.insert(current, current_coords)
            $coords_to_id = $coords_to_id.insert(current_coords, current)
        }
    }

    center_coords = (
        (zero_coords.0 + len + zero_coords.0) / 2,
        (zero_coords.1 + len + zero_coords.1) / 2,
    )
    Stdout.line!(
        \\center = ${$coords_to_id.get(center_coords)?.to_str()}, ${center_coords |> Str.inspect}
        \\1, ${$id_to_coords.get(1)? |> Str.inspect}
        \\2, ${$id_to_coords.get(2)? |> Str.inspect}
        \\3, ${$id_to_coords.get(3)? |> Str.inspect}
        \\2026, ${$id_to_coords.get(2026)? |> Str.inspect}
    )
}

build_complete_connections : Dict(U16, Set(U16)) -> Dict(U16, Set(U16))
build_complete_connections = |lights| {
    var $lights = lights
    for (id, neighbours) in lights {
        for neighbour in neighbours {
            $lights = $lights.update(
                neighbour,
                |neighbours_of_neighbour| Ok((neighbours_of_neighbour ?? Set.empty()).insert(id)),
            )
        }
    }
    $lights
}

build_axis : Dict(U16, Set(U16)),
             Dict(U16, (U16, U16)),
             Dict((U16, U16), U16),
             U16,
             [Horizontal, Vertical] -> {
                 id_to_coords: Dict(U16, (U16, U16)),
                 coords_to_id: Dict((U16, U16), U16),
             }
build_axis = |lights, id_to_coords, coords_to_id, zero, direction| {
    var $id_to_coords = id_to_coords
    var $coords_to_id = coords_to_id
    zero_neighbours = (lights.get(zero) ?? unreachable()).to_list()
    zero_coords = $id_to_coords.get(zero) ?? unreachable()
    (one, one_coords, get_next) = match direction {
        Horizontal => (
            zero_neighbours.get(0) ?? unreachable(),
            (zero_coords.0, zero_coords.1 + 1),
            |(x, y)| (x, y + 1),
        )
        Vertical => (
            zero_neighbours.get(1) ?? unreachable(),
            (zero_coords.0 + 1, zero_coords.1),
            |(x, y)| (x + 1, y),
        )
    }
    var $prev = zero
    var $current = one
    var $current_coords = one_coords
    while True {
        $id_to_coords = $id_to_coords.insert($current, $current_coords)
        $coords_to_id = $coords_to_id.insert($current_coords, $current)
        neighbours = lights.get($current) ?? unreachable()
        if neighbours.len() == 2 {
            return { id_to_coords: $id_to_coords, coords_to_id: $coords_to_id }
        }
        prev = $current
        $current = neighbours
            .iter()
            .keep_if(
                |neighbour|
                    (lights.get(neighbour) ?? unreachable()).len() <= 3 and neighbour != $prev,
            )
            |> first
        $prev = prev
        $current_coords = get_next($current_coords)
    }
}

find_common : Dict(U16, Set(U16)), Dict(U16, (U16, U16)), U16, U16 -> U16
find_common = |lights, id_to_coords, left, up|
    (lights.get(left) ?? unreachable())
        .intersection(lights.get(up) ?? unreachable())
        .iter()
        .drop_if(|neighbour| id_to_coords.contains(neighbour))
        |> first


first : Iter(a) -> a
first = |iter| {
    for x in iter {
        return x
    }
    unreachable()
}
unreachable = || crash "unreachable"
