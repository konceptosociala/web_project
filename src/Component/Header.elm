module Component.Header exposing (Config, view)

import Data.Category as Category
import Html exposing (Html, a, button, div, header, li, nav, span, text, ul)
import Html.Attributes exposing (attribute, class, classList, href, type_)
import Html.Events exposing (onClick)
import Route exposing (Route)


type alias Config msg =
    { route : Route
    , slider : Html msg
    , account : Html msg
    , dropdown : Maybe String
    , navOpen : Bool
    , favoritesCount : Int
    , cartCount : Int
    , onToggleNav : msg
    , onToggleDropdown : String -> msg
    }


view : Config msg -> Html msg
view config =
    header [ class "site-header" ]
        [ config.slider
        , div [ class "site-header__bar" ]
            [ a [ href (Route.href Route.Home), class "brand" ] [ text "Сувенірна крамниця" ]
            , button
                [ type_ "button"
                , class "nav-toggle"
                , attribute "aria-label" "Меню"
                , attribute "aria-expanded"
                    (if config.navOpen then
                        "true"

                     else
                        "false"
                    )
                , onClick config.onToggleNav
                ]
                [ span [ class "nav-toggle__bar" ] [] ]
            , nav
                [ class "main-menu"
                , classList [ ( "is-open", config.navOpen ) ]
                , attribute "aria-label" "Головне меню"
                ]
                [ ul [ class "main-menu__list" ]
                    [ link config "Головна" Route.Home
                    , dropdown config "catalog" "Каталог" catalogItems
                    , link config "Галерея" Route.Gallery
                    , link config "Про нас" Route.About
                    , link config "Контакти" Route.Contacts
                    ]
                ]
            , div [ class "site-header__tools" ]
                [ counter "♥" "Обране" config.favoritesCount Route.Favorites
                , counter "🛒" "Кошик" config.cartCount Route.Cart
                , config.account
                ]
            ]
        ]


catalogItems : List ( String, Route )
catalogItems =
    ( "Усі сувеніри", Route.catalog Nothing )
        :: List.map (\category -> ( category.label, Route.catalog (Just category.id) )) Category.all


link : Config msg -> String -> Route -> Html msg
link config label route =
    li [ class "main-menu__item" ]
        [ a
            [ href (Route.href route)
            , class "main-menu__link"
            , classList [ ( "is-active", Route.isActive config.route route ) ]
            ]
            [ text label ]
        ]


dropdown : Config msg -> String -> String -> List ( String, Route ) -> Html msg
dropdown config key label items =
    let
        isOpen =
            config.dropdown == Just key
    in
    li
        [ class "main-menu__item main-menu__item--has-sub"
        , classList [ ( "is-open", isOpen ) ]
        ]
        [ button
            [ type_ "button"
            , class "main-menu__link"
            , attribute "aria-haspopup" "true"
            , attribute "aria-expanded"
                (if isOpen then
                    "true"

                 else
                    "false"
                )
            , onClick (config.onToggleDropdown key)
            ]
            [ text (label ++ " ▾") ]
        , ul [ class "main-menu__sub" ]
            (List.map
                (\( itemLabel, route ) ->
                    li []
                        [ a [ href (Route.href route), class "main-menu__sub-link" ] [ text itemLabel ] ]
                )
                items
            )
        ]


counter : String -> String -> Int -> Route -> Html msg
counter symbol label count route =
    a
        [ href (Route.href route)
        , class "tool-link"
        , attribute "aria-label" (label ++ ": " ++ String.fromInt count)
        ]
        [ span [ attribute "aria-hidden" "true" ] [ text symbol ]
        , span [ class "tool-link__count" ] [ text (String.fromInt count) ]
        ]
