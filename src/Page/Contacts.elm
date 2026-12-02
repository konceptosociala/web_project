module Page.Contacts exposing (view)

import Html exposing (Html, address, div, h1, node, p, text)
import Html.Attributes exposing (attribute, class)


view : Html msg
view =
    div []
        [ h1 [ class "h3 mb-3" ] [ text "Контакти" ]
        , div [ class "row g-4" ]
            [ div [ class "col-12 col-lg-4" ]
                [ address []
                    [ p [ class "mb-1" ] [ text "м. Київ, вул. Сковороди, 2" ]
                    , p [ class "mb-1" ] [ text "Тел.: +380 44 000 00 00" ]
                    , p [ class "mb-1" ] [ text "Пошта: hello@souvenir.example" ]
                    ]
                , p [ class "text-muted" ] [ text "Пн–Сб: 10:00–19:00" ]
                ]
            , div [ class "col-12 col-lg-8" ]
                [ node "leaflet-map"
                    [ attribute "lat" "50.4655"
                    , attribute "lng" "30.5189"
                    , attribute "zoom" "16"
                    , attribute "label" "Сувенірна крамниця"
                    ]
                    []
                ]
            ]
        ]
