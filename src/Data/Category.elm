module Data.Category exposing (Category, all, label)


type alias Category =
    { id : String
    , label : String
    }


all : List Category
all =
    [ { id = "ceramics", label = "Кераміка" }
    , { id = "textile", label = "Текстиль" }
    , { id = "wood", label = "Вироби з дерева" }
    , { id = "jewelry", label = "Прикраси" }
    , { id = "magnets", label = "Магніти та листівки" }
    , { id = "food", label = "Смаколики" }
    ]


label : String -> String
label id =
    all
        |> List.filter (\category -> category.id == id)
        |> List.head
        |> Maybe.map .label
        |> Maybe.withDefault id
