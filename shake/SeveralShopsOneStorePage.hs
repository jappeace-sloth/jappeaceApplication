{-# LANGUAGE OverloadedStrings #-}

-- | Landing page for merchants who sell under several shop names and want
-- one Shopify store behind them. Ads point here to test demand before
-- anything is built as an app (Jappie, 15 Dec 2026).
--
-- Decision: the page sells a one-time build in the merchant's own theme, not
-- an app subscription. An app was estimated at 7 to 10 weeks of work for an
-- unproven channel; the theme build exists for one client, on preview domains
-- (jappiesoft projects/bad-winkel/thema-sites). That build is in Horizon and has
-- no sitemap per site or robots.txt yet; the page still offers any theme and
-- both files, since each build is made for its client (Jappie, 15 Dec 2026).
module SeveralShopsOneStorePage
  ( severalShopsOneStorePage
  ) where

import Data.Text (Text)
import Text.Blaze.Html5 (Html, (!))
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as A

import PageChrome
  ( FaqAnswer
  , FaqQuestion
  , PageMeta(..)
  , faqAnswerText
  , faqPageJsonLd
  , renderFaqItemCollapsible
  , toHtml
  , toValue
  , webwinkelverhuisMeetLink
  )
import WebwinkelTemplates
  ( HoeHetWerktStap(..)
  , hoeHetWerktSectie
  , webwinkelBaseTemplate
  )

severalShopsOneStorePage :: Html
severalShopsOneStorePage = webwinkelBaseTemplate severalShopsMeta $
  H.main $ do
    H.section ! A.class_ "hero" $
      H.div ! A.class_ "hero-grid" $ do
        H.div $ do
          H.h1 "Meerdere webshops in \233\233n Shopify-winkel"
          H.p ! A.class_ "subtitle" $ toHtml ("Verkoop je onder meerdere namen? We voegen je webshops samen tot \233\233n Shopify-winkel. Je beheert \233\233n voorraad en \233\233n productlijst, en elke webshop houdt zijn eigen domein, naam, menu en assortiment. We bouwen het eenmalig in je thema, vanaf \8364" <> startingPriceEuro <> ", dus zonder app met maandkosten." :: Text)
          H.div ! A.class_ "hero-knoppen" $ do
            H.a ! A.href webwinkelverhuisMeetLink ! A.class_ "cta-button" $ "Plan een gesprek"
            H.a ! A.href "/offerte.html" ! A.class_ "cta-button cta-button-secondary" $ "Vraag een offerte"
        H.img ! A.class_ "hero-image"
              ! A.src "/illustratie-meerdere-webshops.svg"
              ! A.alt "Drie webshops in eigen kleuren die samenkomen in \233\233n winkel"
              ! A.width "400" ! A.height "300"

    H.section ! A.class_ "for-who" ! A.id "herken-je-dit" $ do
      H.h2 "Herken je dit?"
      H.ul ! A.class_ "card-grid" $ mapM_ situationCard situationCards

    H.section ! A.class_ "results" ! A.id "wat-elke-webshop-houdt" $ do
      H.h2 "Wat elke webshop houdt"
      H.dl ! A.class_ "waarom-rijen" $ mapM_ keptFeatureRow keptFeatures
      H.p "Wat de webshops delen: \233\233n afrekenpagina en \233\233n klantenbestand. Klanten rekenen af op het domein van hun webshop, maar de afrekenpagina ziet er voor elke webshop hetzelfde uit."

    -- Decision: compare with "een app", not with Umbrella by name (Jappie,
    -- 15 Dec 2026). Dutch merchants do not know it, naming it advertises it,
    -- and claims about one young app go stale. So the rows only state what
    -- follows from being a subscription app for several domains.
    H.section ! A.class_ "about" ! A.id "verschil-met-een-app" $ do
      H.h2 "Wat is het verschil met een app?"
      H.p "Voor meerdere domeinen in \233\233n winkel kun je ook een Shopify-app nemen. Zo'n app regelt vooral wat Google ziet: een eigen sitemap en canonical per domein. Wij regelen ook welke producten je klanten per webshop zien, en we voegen bestaande webshops samen."
      H.table ! A.class_ "vergelijking" $ do
        H.thead $ H.tr $ do
          H.th ""
          H.th ! A.scope "col" $ "Webwinkelverhuis"
          H.th ! A.scope "col" $ "Een app"
        H.tbody $ mapM_ comparisonRow comparisonRows
      H.p "Wil je alleen een sitemap per domein, en wil je het vandaag nog zelf installeren? Dan is een app sneller geregeld. Wil je dat klanten per webshop alleen het eigen assortiment zien, of wil je bestaande webshops samenvoegen, dan bouwen wij het."

    hoeHetWerktSectie
      [ HoeHetWerktStap "Gesprek" "We bekijken je webshops, je thema en wat elke webshop apart nodig heeft. Je krijgt een vaste prijs."
      , HoeHetWerktStap "Testwinkel" "We bouwen alles in een testwinkel, met elk domein op een eigen testadres. Je huidige webshops blijven open."
      , HoeHetWerktStap "Live" "Klopt alles per webshop? Dan koppelen we je domeinen aan de nieuwe winkel."
      ]

    H.section ! A.class_ "about" $ do
      H.h2 "Veelgestelde vragen"
      H.div ! A.class_ "faq" $ mapM_ renderFaqItemCollapsible severalShopsFaq

    H.section ! A.class_ "final-cta" $ do
      H.h2 "Meerdere webshops, \233\233n winkel?"
      H.p "We bekijken samen of het bij jouw webshops past. Gratis en vrijblijvend."
      H.a ! A.href webwinkelverhuisMeetLink ! A.class_ "cta-button" $ "Plan een gesprek"

severalShopsMeta :: PageMeta
severalShopsMeta = PageMeta
  { pageMetaTitle       = "Meerdere webshops in \233\233n Shopify-winkel | Webwinkelverhuis"
  , pageMetaDescription = "\201\233n Shopify-winkel achter al je webshops: \233\233n voorraad en \233\233n beheer, per webshop een eigen domein, menu en assortiment. Eenmalig, vanaf \8364" <> startingPriceEuro <> "."
  , pageMetaLang        = "nl"
  , pageMetaCanonical   = Just severalShopsUrl
  , pageMetaOgImage     = Nothing
  , pageMetaSwitchUrl   = Nothing
  -- serviceJsonLd is left out: it announces a migration offer at the
  -- migration base price, which this page does not show.
  , pageMetaExtraHead   = faqPageJsonLd severalShopsFaq
  }

severalShopsUrl :: Text
severalShopsUrl = "https://webwinkelverhuis.nl/meerdere-webshops-een-shopify.html"

-- | Dutch thousands notation, shown after a euro sign. A floor, not a
-- price list: the real price is set per conversation (Jappie, 15 Dec 2026).
startingPriceEuro :: Text
startingPriceEuro = "1.000"

data SituationCard = SituationCard
  { situationIcon :: Text
  , situationIconAlt :: Text
  , situationTitle :: Text
  , situationText :: Text
  }

situationCard :: SituationCard -> Html
situationCard card =
  H.li ! A.class_ "card" $ do
    H.img ! A.class_ "card-icon" ! A.src (toValue (situationIcon card))
          ! A.alt (toValue (situationIconAlt card)) ! A.width "56" ! A.height "56"
    H.h3 (toHtml (situationTitle card))
    H.p (toHtml (situationText card))

situationCards :: [SituationCard]
situationCards =
  [ SituationCard "/icoon-prijsstijging.svg" "Stijgende prijsgrafiek" "Twee Shopify-winkels naast elkaar"
      "Twee abonnementen, elke app twee keer, en een sync-app die de voorraad gelijk moet houden. In \233\233n winkel is er maar \233\233n voorraad."
  , SituationCard "/icoon-producten.svg" "Doos met producten" "Webshops op een ander platform"
      "Een webshop per merk op Magento, WooCommerce, MijnWebwinkel of Lightspeed? We verhuizen ze samen naar \233\233n Shopify-winkel."
  , SituationCard "/icoon-redirects.svg" "Pijl die een nieuwe route neemt" "Al meerdere domeinen op \233\233n winkel"
      "Dan toont elk domein de hele catalogus, en ziet Google dezelfde producten op elk domein. Wij maken er echte losse webshops van."
  ]

data KeptFeature = KeptFeature
  { keptFeatureName :: Text
  , keptFeatureText :: Text
  }

keptFeatureRow :: KeptFeature -> Html
keptFeatureRow feature =
  H.div $ do
    H.dt (toHtml (keptFeatureName feature))
    H.dd (toHtml (keptFeatureText feature))

keptFeatures :: [KeptFeature]
keptFeatures =
  [ KeptFeature "Eigen naam en domein"
      "De naam van de webshop staat in de paginatitel, het logo en de footer. Een product kan per webshop een eigen titel en omschrijving in Google krijgen."
  , KeptFeature "Eigen menu en homepage"
      "Elk domein heeft zijn eigen menu en toont op de homepage zijn eigen producten."
  , KeptFeature "Eigen assortiment"
      "Zoeken, zoeksuggesties, categoriepagina's en gerelateerde producten tonen alleen wat die webshop verkoopt. Een product mag ook in meer webshops tegelijk staan. E\233n beperking: we filteren per pagina. Bij een zoekopdracht met meer dan 250 treffers, of een categorie die meer webshops delen, kan een pagina dun lijken terwijl er op een volgende pagina nog eigen producten staan, en telt de teller alle webshops mee."
  , KeptFeature "Bezoekers komen goed terecht"
      "Opent iemand een product van een andere webshop, bijvoorbeeld via een oude link, dan gaat hij meteen door naar de webshop die het verkoopt."
  , KeptFeature "Oude links per domein"
      "Had hetzelfde oude adres op twee webshops een andere pagina? Dan komt elke bezoeker op de juiste pagina van zijn eigen webshop."
  , KeptFeature "Apart voor Google"
      "Elke productpagina wijst Google naar de webshop die het product verkoopt."
  , KeptFeature "Bestellingen met herkomst"
      "Bij een bestelling uit het winkelmandje zie je via welke webshop de klant afrekende."
  ]

data ComparisonRow = ComparisonRow
  { comparisonTopic :: Text
  , comparisonOurs :: Text
  , comparisonApp :: Text
  }

-- | The data-label attributes carry the column names into the stacked
-- phone layout, where the table head is hidden.
comparisonRow :: ComparisonRow -> Html
comparisonRow row =
  H.tr $ do
    H.th ! A.scope "row" $ toHtml (comparisonTopic row)
    H.td ! A.class_ "wij" ! H.dataAttribute "label" "Webwinkelverhuis" $ toHtml (comparisonOurs row)
    H.td ! H.dataAttribute "label" "Een app" $ toHtml (comparisonApp row)

comparisonRows :: [ComparisonRow]
comparisonRows =
  [ ComparisonRow "Kosten"
      ("Eenmalig, vanaf \8364" <> startingPriceEuro <> "; vaste prijs vooraf")
      "Elke maand, zolang je de app gebruikt"
  , ComparisonRow "Zoeken en categorie\235n"
      "Per webshop alleen de eigen producten"
      "Gericht op wat Google ziet, niet op wat je klanten zien"
  , ComparisonRow "Sitemap en robots.txt per webshop"
      "Ja, een eigen sitemap en robots.txt per domein"
      "Daar is zo'n app voor"
  , ComparisonRow "Bestaande webshops samenvoegen"
      "Ja, met de oude links per domein"
      "Nee: een app werkt in de winkel die je al hebt"
  , ComparisonRow "Thema"
      "Elk thema: we bouwen het in het thema dat je al hebt"
      "Meestal elk thema, zelf te installeren"
  , ComparisonRow "Als je stopt"
      "Niets op te zeggen: de code staat in je eigen thema"
      "Wat de app voor je bijhoudt, stopt met het abonnement"
  ]

severalShopsFaq :: [(FaqQuestion, FaqAnswer)]
severalShopsFaq =
  [ ( "Wat kost het?"
    , faqAnswerText ("Vanaf \8364" <> startingPriceEuro <> ", eenmalig. Wat het voor jou wordt, hangt af van het aantal webshops, je thema en of we bestaande webshops verhuizen. Na het gesprek krijg je een vaste prijs.") )
  , ( "Waarom geen app?"
    , faqAnswerText "Een app kost elke maand geld zolang je hem gebruikt. Wij bouwen het eenmalig in je thema. Daarna is het van jou en blijft het werken, ook zonder ons." )
  , ( "Kan ik twee Shopify-winkels samenvoegen?"
    , faqAnswerText "Ja. Je producten komen in \233\233n winkel met \233\233n voorraad, en de oude links van beide domeinen blijven werken. Welke klantgegevens en bestellingen mee moeten, spreken we vooraf af." )
  , ( "Wat gebeurt er als Shopify mijn thema bijwerkt?"
    , faqAnswerText "Je aangepaste thema blijft werken zoals het is. Wil je een nieuwe versie van het thema, dan zetten we de aanpassing daarin over. Dat is apart werk, met een prijs vooraf." )
  , ( "Kan elke webshop eigen verzendkosten en bestelmails hebben?"
    , faqAnswerText "Vaak wel, maar het hangt af van je assortiment. Shopify heeft \233\233n set bestelmails en \233\233n afzender voor de hele winkel; de inhoud kan per webshop verschillen. We bespreken vooraf wat je nodig hebt en zetten het in de offerte." )
  , ( "Werkt het met mijn thema?"
    , faqAnswerText "Ja. We bouwen het in het thema dat je al hebt. In het gesprek bekijken we je thema, en daarna krijg je een vaste prijs." )
  ]
