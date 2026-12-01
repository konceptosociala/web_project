module Component.Auth exposing (Model, Msg(..), init, update, view)

import Data.Session exposing (User)
import Html exposing (Html, button, div, form, input, label, span, text)
import Html.Attributes exposing (attribute, class, for, id, type_, value)
import Html.Events exposing (onClick, onInput, onSubmit)

type alias Model =
    { open : Bool
    , name : String
    , email : String
    , error : Maybe String
    }

type Msg
    = Toggle
    | Close
    | NameInput String
    | EmailInput String
    | Submit

type alias Config msg =
    { toMsg : Msg -> msg
    , onLogout : msg
    }

init : Model
init =
    { open = False
    , name = ""
    , email = ""
    , error = Nothing
    }

update : Msg -> Model -> ( Model, Maybe User )
update msg model =
    case msg of
        Toggle ->
            ( { model | open = not model.open, error = Nothing }, Nothing )

        Close ->
            ( { model | open = False }, Nothing )

        NameInput value ->
            ( { model | name = value }, Nothing )

        EmailInput value ->
            ( { model | email = value }, Nothing )

        Submit ->
            case validate model of
                Ok user ->
                    ( { init | open = False }, Just user )

                Err message ->
                    ( { model | error = Just message }, Nothing )

validate : Model -> Result String User
validate model =
    let
        name =
            String.trim model.name

        email =
            String.trim model.email
    in
    if String.isEmpty name then
        Err "Вкажіть ім'я."

    else if not (String.contains "@" email && String.contains "." email) then
        Err "Вкажіть коректну електронну пошту."

    else
        Ok { name = name, email = email }

view : Config msg -> Maybe User -> Model -> Html msg
view config maybeUser model =
    case maybeUser of
        Just user ->
            div [ class "account d-flex align-items-center gap-2" ]
                [ span [ class "account__avatar", attribute "aria-hidden" "true" ] [ text (initial user.name) ]
                , span [ class "account__name d-none d-lg-inline" ] [ text user.name ]
                , button [ type_ "button", class "btn btn-sm btn-outline-light", onClick config.onLogout ] [ text "Вийти" ]
                ]

        Nothing ->
            div [ class "account position-relative" ]
                [ button
                    [ type_ "button"
                    , class "btn btn-sm btn-light"
                    , attribute "aria-expanded"
                        (if model.open then
                            "true"

                         else
                            "false"
                        )
                    , onClick (config.toMsg Toggle)
                    ]
                    [ text "Увійти" ]
                , if model.open then
                    viewForm config model

                  else
                    text ""
                ]

viewForm : Config msg -> Model -> Html msg
viewForm config model =
    form [ class "account__panel card card-body", onSubmit (config.toMsg Submit) ]
        [ div [ class "mb-2" ]
            [ label [ for "auth-name", class "form-label small mb-1" ] [ text "Ім'я" ]
            , input [ id "auth-name", type_ "text", class "form-control form-control-sm", value model.name, onInput (NameInput >> config.toMsg) ] []
            ]
        , div [ class "mb-2" ]
            [ label [ for "auth-email", class "form-label small mb-1" ] [ text "Пошта" ]
            , input [ id "auth-email", type_ "email", class "form-control form-control-sm", value model.email, onInput (EmailInput >> config.toMsg) ] []
            ]
        , case model.error of
            Just message ->
                div [ class "text-danger small mb-2", attribute "role" "alert" ] [ text message ]

            Nothing ->
                text ""
        , div [ class "d-flex gap-2" ]
            [ button [ type_ "submit", class "btn btn-sm btn-primary flex-grow-1" ] [ text "Увійти" ]
            , button [ type_ "button", class "btn btn-sm btn-outline-secondary", onClick (config.toMsg Close) ] [ text "Скасувати" ]
            ]
        ]

initial : String -> String
initial name = name 
    |> String.left 1 
    |> String.toUpper
