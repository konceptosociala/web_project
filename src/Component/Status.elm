module Component.Status exposing (empty, failure, loading)

import Html exposing (Html, button, div, p, span, text)
import Html.Attributes exposing (attribute, class, type_)
import Html.Events exposing (onClick)


loading : Html msg
loading =
    div [ class "status text-center py-5", attribute "role" "status" ]
        [ div [ class "spinner-border text-primary" ] []
        , span [ class "visually-hidden" ] [ text "Завантаження…" ]
        ]


failure : String -> msg -> Html msg
failure message onRetry =
    div [ class "alert alert-danger d-flex flex-wrap align-items-center gap-3", attribute "role" "alert" ]
        [ span [ class "flex-grow-1" ] [ text ("Не вдалося завантажити дані. " ++ message) ]
        , button [ type_ "button", class "btn btn-outline-danger btn-sm", onClick onRetry ] [ text "Спробувати ще раз" ]
        ]


empty : String -> Html msg
empty message =
    div [ class "status text-center text-muted py-5" ] [ p [ class "mb-0" ] [ text message ] ]
