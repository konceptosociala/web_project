module Api exposing (getProducts)

import Data.Product as Product exposing (Product)
import Http


getProducts : (Result Http.Error (List Product) -> msg) -> Cmd msg
getProducts toMsg =
    Http.request
        { method = "GET"
        , headers = []
        , url = "data/products.json"
        , body = Http.emptyBody
        , expect = Http.expectJson toMsg Product.listDecoder
        , timeout = Just 10000
        , tracker = Nothing
        }
