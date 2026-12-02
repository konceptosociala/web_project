module Component.Pagination exposing (view)

import Html exposing (Html, button, li, nav, span, text, ul)
import Html.Attributes exposing (attribute, class, disabled, type_)
import Html.Events exposing (onClick)


type alias Config msg =
    { page : Int
    , pages : Int
    , onPage : Int -> msg
    }


view : Config msg -> Html msg
view config =
    if config.pages <= 1 then
        text ""

    else
        nav [ attribute "aria-label" "Сторінки" ]
            [ ul [ class "pagination justify-content-center flex-wrap mb-0" ]
                (step config "‹" "Попередня сторінка" (config.page - 1) (config.page <= 1)
                    :: List.map (item config) (visible config.page config.pages)
                    ++ [ step config "›" "Наступна сторінка" (config.page + 1) (config.page >= config.pages) ]
                )
            ]


step : Config msg -> String -> String -> Int -> Bool -> Html msg
step config symbol label target isDisabled =
    li [ class "page-item", pageItemState isDisabled ]
        [ button
            [ type_ "button"
            , class "page-link"
            , attribute "aria-label" label
            , disabled isDisabled
            , onClick (config.onPage target)
            ]
            [ text symbol ]
        ]


pageItemState : Bool -> Html.Attribute msg
pageItemState isDisabled =
    class
        (if isDisabled then
            "disabled"

         else
            ""
        )


item : Config msg -> Maybe Int -> Html msg
item config entry =
    case entry of
        Nothing ->
            li [ class "page-item disabled" ] [ span [ class "page-link" ] [ text "…" ] ]

        Just number ->
            li
                [ class "page-item"
                , class
                    (if number == config.page then
                        "active"

                     else
                        ""
                    )
                ]
                [ button
                    [ type_ "button"
                    , class "page-link"
                    , attribute "aria-label" ("Сторінка " ++ String.fromInt number)
                    , onClick (config.onPage number)
                    ]
                    [ text (String.fromInt number) ]
                ]


visible : Int -> Int -> List (Maybe Int)
visible page pages =
    List.range (page - 1) (page + 1)
        |> (++) [ 1, pages ]
        |> List.filter (\number -> number >= 1 && number <= pages)
        |> List.sort
        |> unique
        |> withGaps


unique : List Int -> List Int
unique =
    List.foldr
        (\number accumulator ->
            case accumulator of
                next :: _ ->
                    if next == number then
                        accumulator

                    else
                        number :: accumulator

                [] ->
                    [ number ]
        )
        []


withGaps : List Int -> List (Maybe Int)
withGaps numbers =
    case numbers of
        [] ->
            []

        first :: rest ->
            List.foldl
                (\number ( previous, accumulator ) ->
                    if number - previous > 1 then
                        ( number, Just number :: Nothing :: accumulator )

                    else
                        ( number, Just number :: accumulator )
                )
                ( first, [ Just first ] )
                rest
                |> Tuple.second
                |> List.reverse
