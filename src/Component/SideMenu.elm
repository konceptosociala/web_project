module Component.SideMenu exposing (view)

import Data.Category as Category
import Html exposing (Html, a, hr, li, nav, span, text, ul)
import Html.Attributes exposing (attribute, class, classList, href)
import Route exposing (Route)


type Node
    = Link String Route (List Node)
    | Label String (List Node)
    | Separator


tree : List Node
tree =
    [ Link "Головна" Route.Home []
    , Separator
    , Link "Каталог"
        (Route.catalog Nothing)
        [ Label "За категоріями"
            (List.map (\category -> Link category.label (Route.catalog (Just category.id)) []) Category.all)
        ]
    , Link "Обране" Route.Favorites []
    , Link "Кошик" Route.Cart []
    , Link "Мої замовлення" Route.Orders []
    , Separator
    , Label "Інформація"
        [ Link "Про крамницю" Route.About []
        , Link "Галерея" Route.Gallery []
        , Link "Контакти" Route.Contacts []
        ]
    ]


view : Route -> Bool -> Html msg
view current isOpen =
    nav
        [ class "side-menu"
        , classList [ ( "is-open", isOpen ) ]
        , attribute "aria-label" "Додаткове меню"
        ]
        [ ul [ class "side-menu__list" ] (List.map (viewNode current 0) tree) ]


viewNode : Route -> Int -> Node -> Html msg
viewNode current depth node =
    case node of
        Link label route children ->
            li []
                (a
                    [ href (Route.href route)
                    , class "side-menu__item"
                    , classList [ ( "is-active", Route.isActive current route ) ]
                    , depthStyle depth
                    ]
                    [ text label ]
                    :: viewChildren current depth children
                )

        Label label children ->
            li []
                (span
                    [ class "side-menu__item side-menu__item--label"
                    , depthStyle depth
                    ]
                    [ text label ]
                    :: viewChildren current depth children
                )

        Separator ->
            li [ class "side-menu__separator" ] [ hr [] [] ]


depthStyle : Int -> Html.Attribute msg
depthStyle depth =
    attribute "style" ("--depth:" ++ String.fromInt depth)


viewChildren : Route -> Int -> List Node -> List (Html msg)
viewChildren current depth children =
    if List.isEmpty children then
        []

    else
        [ ul [ class "side-menu__list" ] (List.map (viewNode current (depth + 1)) children) ]
