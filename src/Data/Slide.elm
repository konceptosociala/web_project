module Data.Slide exposing (Slide, all)


type alias Slide =
    { image : String
    , title : String
    , text : String
    }


all : List Slide
all =
    [ { image = "https://picsum.photos/seed/slide-1/1600/500"
      , title = "Ремесла з усієї України"
      , text = "Кераміка, текстиль та різьба від майстрів."
      }
    , { image = "https://picsum.photos/seed/slide-2/1600/500"
      , title = "Подарунки з історією"
      , text = "Кожна річ виготовлена вручну."
      }
    , { image = "https://picsum.photos/seed/slide-3/1600/500"
      , title = "Смаки Карпат"
      , text = "Мед, трав'яні чаї та домашні сиропи."
      }
    ]
