module Component.Slider exposing (view)

import Data.Slide exposing (Slide)
import Html exposing (Html, button, div, h2, img, p, text)
import Html.Attributes exposing (alt, attribute, class, classList, src, type_)
import Html.Events exposing (onClick)


type alias Config msg =
    { index : Int
    , onPrev : msg
    , onNext : msg
    , onSelect : Int -> msg
    }


view : Config msg -> List Slide -> Html msg
view config slides =
    div [ class "slider", attribute "aria-roledescription" "carousel" ]
        [ div [ class "slider__track" ] (List.indexedMap (slide config.index) slides)
        , button [ type_ "button", class "slider__arrow slider__arrow--prev", attribute "aria-label" "Попередній слайд", onClick config.onPrev ] [ text "‹" ]
        , button [ type_ "button", class "slider__arrow slider__arrow--next", attribute "aria-label" "Наступний слайд", onClick config.onNext ] [ text "›" ]
        , div [ class "slider__dots" ] (List.indexedMap (dot config) slides)
        ]


slide : Int -> Int -> Slide -> Html msg
slide current index data =
    div
        [ class "slider__slide"
        , classList [ ( "is-active", index == current ) ]
        , attribute "aria-hidden"
            (if index == current then
                "false"

             else
                "true"
            )
        ]
        [ img
            [ src data.image
            , alt ""
            , attribute "loading"
                (if index == 0 then
                    "eager"

                 else
                    "lazy"
                )
            ]
            []
        , div [ class "slider__caption" ]
            [ h2 [ class "h4 mb-1" ] [ text data.title ]
            , p [ class "mb-0" ] [ text data.text ]
            ]
        ]


dot : Config msg -> Int -> Slide -> Html msg
dot config index _ =
    button
        [ type_ "button"
        , class "slider__dot"
        , classList [ ( "is-active", index == config.index ) ]
        , attribute "aria-label" ("Слайд " ++ String.fromInt (index + 1))
        , onClick (config.onSelect index)
        ]
        []
