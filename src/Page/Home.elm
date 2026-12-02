module Page.Home exposing (Config, view)

import Component.ProductCard as ProductCard
import Component.Status as Status
import Data.Product exposing (Product)
import Data.Remote exposing (Remote(..))
import Data.Session exposing (Session)
import Html exposing (Html, a, div, h1, h2, p, section, text)
import Html.Attributes exposing (class, href)
import Route


type alias Config msg =
    { onFavorite : Int -> msg
    , onAddToCart : Int -> msg
    , onRetry : msg
    }


view : Config msg -> Session -> Remote (List Product) -> Html msg
view config session products =
    div []
        [ section [ class "mb-4" ]
            [ h1 [ class "h2" ] [ text "Ласкаво просимо!" ]
            , p [ class "lead" ] [ text "Українські сувеніри, виготовлені вручну: кераміка, текстиль, різьба та смаколики." ]
            , a [ href (Route.href (Route.catalog Nothing)), class "btn btn-primary" ] [ text "Перейти до каталогу" ]
            ]
        , section []
            [ h2 [ class "h4 mb-3" ] [ text "Найвище оцінені" ]
            , case products of
                Loading ->
                    Status.loading

                Failed message ->
                    Status.failure message config.onRetry

                Loaded all ->
                    div [ class "product-grid" ]
                        (all
                            |> List.sortBy (.rating >> negate)
                            |> List.take 4
                            |> List.map (ProductCard.view { onFavorite = config.onFavorite, onAddToCart = config.onAddToCart } session)
                        )
            ]
        ]
