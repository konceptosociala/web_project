module Page.About exposing (view)

import Html exposing (Html, div, h1, p, text)
import Html.Attributes exposing (class)


view : Html msg
view =
    div [ class "prose" ]
        [ h1 [ class "h3" ] [ text "Про крамницю" ]
        , p [] [ text "Ми працюємо з майстрами з різних регіонів України та пропонуємо речі, у яких збережено традиції і сучасний дизайн." ]
        , p [] [ text "Кожен сувенір проходить перевірку якості, а частина прибутку йде на підтримку локальних ремісничих спільнот." ]
        , p [] [ text "Замовлення пакуємо вручну та відправляємо протягом двох робочих днів." ]
        ]
