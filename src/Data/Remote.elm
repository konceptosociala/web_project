module Data.Remote exposing (Remote(..), fromResult)

import Http


type Remote a
    = Loading
    | Failed String
    | Loaded a


fromResult : Result Http.Error a -> Remote a
fromResult result =
    case result of
        Ok value ->
            Loaded value

        Err error ->
            Failed (errorMessage error)


errorMessage : Http.Error -> String
errorMessage error =
    case error of
        Http.BadUrl _ ->
            "Некоректна адреса запиту."

        Http.Timeout ->
            "Сервер не відповів вчасно."

        Http.NetworkError ->
            "Немає з'єднання з мережею."

        Http.BadStatus status ->
            "Сервер повернув помилку " ++ String.fromInt status ++ "."

        Http.BadBody _ ->
            "Отримано пошкоджені дані."
