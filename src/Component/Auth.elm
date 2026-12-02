module Component.Auth exposing (Model, Msg, close, failed, init, isOpen, signedIn, update, view)

import Data.User exposing (User)
import Html exposing (Html, button, div, img, p, span, text)
import Html.Attributes exposing (alt, attribute, class, disabled, src, type_)
import Html.Events exposing (onClick)
import Ports


type alias Model =
    { open : Bool
    , pending : Bool
    , error : Maybe String
    }


type Msg
    = Toggle
    | Close
    | SignIn String
    | SignOut


type alias Config msg =
    { toMsg : Msg -> msg
    }


init : Model
init =
    { open = False
    , pending = False
    , error = Nothing
    }


isOpen : Model -> Bool
isOpen model =
    model.open


close : Model -> Model
close model =
    { model | open = False }


signedIn : Model -> Model
signedIn model =
    { model | open = False, pending = False, error = Nothing }


failed : String -> Model -> Model
failed message model =
    { model
        | pending = False
        , error =
            if String.isEmpty message then
                Nothing

            else
                Just message
    }


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Toggle ->
            ( { model | open = not model.open, error = Nothing }, Cmd.none )

        Close ->
            ( close model, Cmd.none )

        SignIn provider ->
            ( { model | pending = True, error = Nothing }, Ports.signIn provider )

        SignOut ->
            ( model, Ports.signOut () )


view : Config msg -> Maybe User -> Model -> Html msg
view config maybeUser model =
    case maybeUser of
        Just user ->
            div [ class "account d-flex align-items-center gap-2" ]
                [ avatar user
                , span [ class "account__name d-none d-lg-inline" ] [ text user.name ]
                , button [ type_ "button", class "btn btn-sm btn-outline-light", onClick (config.toMsg SignOut) ] [ text "Вийти" ]
                ]

        Nothing ->
            div [ class "account position-relative" ]
                [ button
                    [ type_ "button"
                    , class "btn btn-sm btn-light"
                    , attribute "aria-haspopup" "dialog"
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
                    viewPanel config model

                  else
                    text ""
                ]


avatar : User -> Html msg
avatar user =
    case user.photo of
        Just photo ->
            img
                [ class "account__avatar"
                , src photo
                , alt ""
                , attribute "referrerpolicy" "no-referrer"
                ]
                []

        Nothing ->
            span [ class "account__avatar", attribute "aria-hidden" "true" ] [ text (initial user.name) ]


viewPanel : Config msg -> Model -> Html msg
viewPanel config model =
    div [ class "account__panel card card-body", attribute "role" "dialog", attribute "aria-label" "Вхід" ]
        [ p [ class "small text-muted mb-2" ] [ text "Увійдіть, щоб ваші дані підставлялися під час оформлення замовлення." ]
        , button
            [ type_ "button"
            , class "btn btn-outline-dark w-100 d-flex align-items-center justify-content-center gap-2"
            , disabled model.pending
            , onClick (config.toMsg (SignIn "google"))
            ]
            [ if model.pending then
                span [ class "spinner-border spinner-border-sm", attribute "aria-hidden" "true" ] []

              else
                span [ class "account__provider-icon", attribute "aria-hidden" "true" ] [ text "G" ]
            , text "Увійти через Google"
            ]
        , case model.error of
            Just message ->
                div [ class "text-danger small mt-2", attribute "role" "alert" ] [ text message ]

            Nothing ->
                text ""
        , button [ type_ "button", class "btn btn-sm btn-link w-100 mt-1", onClick (config.toMsg Close) ] [ text "Скасувати" ]
        ]


initial : String -> String
initial name =
    name
        |> String.left 1
        |> String.toUpper
