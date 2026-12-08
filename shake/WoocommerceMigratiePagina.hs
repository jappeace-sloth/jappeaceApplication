{-# LANGUAGE OverloadedStrings #-}

-- | De WooCommerce-migratiepagina, waar de WooCommerce-mails van megavid
-- (CtHarvest.OutreachMail) naar linken; die mails beweren niet meer dan
-- hier staat.
--
-- Decision: de pagina belooft minder onderhoud, geen lagere kosten. Ons
-- eigen artikel woocommerce-vs-shopify vindt WooCommerce met uitbesteed
-- onderhoud vaak even duur, en shopify-checkout-aanpassen-zelf-hosten
-- raadt WooCommerce juist aan wie zelf aan zijn shop bouwt. Deze pagina
-- zegt daarom ook wie beter kan blijven.
module WoocommerceMigratiePagina
  ( woocommerceMigrationPage
  ) where

import Data.Text (Text)
import Text.Blaze.Html5 (Html, (!))
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as A

import PageChrome
  ( FaqAnswer
  , FaqQuestion
  , PageMeta(..)
  , faqAnswerHtml
  , faqAnswerText
  , faqPageJsonLd
  , migratieBasisprijsEuro
  , renderFaqItemCollapsible
  , serviceJsonLd
  , toHtml
  , toValue
  , webwinkelverhuisMeetLink
  )
import WebwinkelTemplates
  ( HoeHetWerktStap(..)
  , WaaromBeeld(..)
  , WaaromPunt(..)
  , hoeHetWerktSectie
  , prijzen
  , waaromViaOnsSectie
  , webwinkelBaseTemplate
  )
import ZelfVerhuizenPaneel (LandingsPagina(..))

woocommerceMigrationPage :: Html
woocommerceMigrationPage = webwinkelBaseTemplate woocommerceMeta $
  H.main $ do
    H.section ! A.class_ "hero" $
      H.div ! A.class_ "hero-grid" $ do
        H.div $ do
          H.h1 "Migreren van WooCommerce naar Shopify"
          H.p ! A.class_ "subtitle" $ "WordPress bijwerken, plugins bijwerken, en dan kijken of je kassa het nog doet. Wil je dat werk niet meer doen of betalen? Wij verhuizen je complete shop naar een platform dat zichzelf bijwerkt. Je betaalt pas na een succesvolle migratie."
          H.a ! A.href "/scan.html" ! A.class_ "cta-button" $ "Beoordeel mijn webshop"
        H.img ! A.class_ "hero-image"
              ! A.src "/illustratie-ontsnappen.svg"
              ! A.alt "Illustratie van dozen die een bevroren webshop verlaten richting een zonnige nieuwe winkel"
              ! A.width "400" ! A.height "300"

    H.section ! A.class_ "for-who" ! A.id "what" $ do
      H.h2 "Wat we migreren"
      H.ul ! A.class_ "card-grid" $ mapM_ migratieKaart migratieKaarten

    -- Decision: de pagina zegt dat we ook naar WooCommerce verhuizen
    -- (Jappie, 8 dec 2026: "our service is about finding the best platform
    -- you could be on", afhankelijk van winkel en winkelier). Verzwijgen
    -- zou botsen met de rekenhulp en de blog, die het al aanbieden.
    H.section ! A.class_ "about" ! A.id "blijven-of-gaan" $ do
      H.h2 "Moet je wel weg bij WooCommerce?"
      H.p "Niet per se. We verhuizen ook winkels n\225\225r WooCommerce. Ons werk is uitzoeken op welk platform jouw winkel het beste draait, en dat verschilt per winkel en per winkelier."
      H.p "Bouw je graag zelf aan je shop, of heb je iets nodig wat Shopify niet toelaat, dan zit je op WooCommerce goed. Alles staat open en alles is aan te passen. Is blijven beter voor je, dan zeggen we dat. Wil je alleen van het onderhoud af, dan kan dat ook met een onderhoudscontract bij ons."
      H.p "Die vrijheid vraagt wel onderhoud. WordPress, je thema en je plugins krijgen updates, en na elke update moeten ze met elkaar blijven werken. Sla je updates over, dan blijven bekende lekken open. Je doet dat werk zelf, of je betaalt er iemand voor."
      H.p "Op Shopify werkt het platform zichzelf bij. Goedkoper is het niet altijd: je betaalt een abonnement, en sommige apps kosten elke maand geld. We zetten de kosten voor jouw shop vooraf naast elkaar, zodat je weet wat een overstap oplevert."
      H.p $ do
        "Meer lezen? Bekijk "
        H.a ! A.href "/blog/woocommerce-vs-shopify-welke-kies-je-na-mijnwebwinkel.html" $ "WooCommerce vs Shopify"
        " of "
        H.a ! A.href "/blog/shopify-checkout-aanpassen-wanneer-zelf-hosten-loont.html" $ "wanneer WooCommerce de betere keuze is"
        "."

    hoeHetWerktSectie
      [ HoeHetWerktStap "Scan" "We lezen je shop uit via de offici\235le WooCommerce-API, of via een export van je database, en zetten alles over naar een testshop."
      , HoeHetWerktStap "Wennen" "De testshop draait naast je WooCommerce-shop, die gewoon doorverkoopt. Je raakt op je gemak bekend met je nieuwe shop."
      , HoeHetWerktStap "DNS-overzet" "Ben je er klaar voor? Dan wijzen we je domein op de nieuwe shop en ben je verhuisd."
      ]

    prijzen WooCommercePagina

    waaromViaOnsSectie WooCommercePagina
      (WaaromBeeld "/assets/beeld/stock-eigenaar-dozen.jpg"
        "Webshop-eigenaar met een stapel dozen in een lichte werkkamer"
        "1200" "1800")
      (H.div ! A.class_ "testimonials" $
        H.blockquote $
          H.p "Producten kopi\235ren kan een goedkope tool ook. Het werk zit in wat daarna komt: je oude links die moeten blijven werken, je thema, je betaalmethoden, en alles wat nu in een plugin zit.")
      [ WaaromPunt "Geen risico" "Je betaalt pas na een succesvolle migratie."
      , WaaromPunt "SEO-behoud" "Elke oude link krijgt een 301-redirect en blijft werken."
      , WaaromPunt "Gecontroleerd" "Na afloop controleren we elke oude link en elk product."
      , WaaromPunt "Vaste prijs" "Geen uurtarief, je weet vooraf wat het kost."
      ]

    H.section ! A.class_ "about" $ do
      H.h2 "Veelgestelde vragen"
      H.div ! A.class_ "faq" $ mapM_ renderFaqItemCollapsible woocommerceFaq

    H.section ! A.class_ "final-cta" $ do
      H.h2 "Klaar voor de overstap?"
      H.p "Plan een gratis, vrijblijvend gesprek. We bekijken samen je webshop en geven direct een inschatting."
      H.a ! A.href webwinkelverhuisMeetLink ! A.class_ "cta-button" $ "Plan een gesprek"

woocommerceMeta :: PageMeta
woocommerceMeta = PageMeta
  { pageMetaTitle       = "Migreren van WooCommerce naar Shopify \8212 Webwinkelverhuis"
  , pageMetaDescription = "Van WooCommerce naar Shopify zonder dataverlies: producten met variaties, klanten, orderhistorie en SEO-redirects. Vaste prijs vanaf \8364" <> migratieBasisprijsEuro <> "."
  , pageMetaLang        = "nl"
  , pageMetaCanonical   = Just woocommerceUrl
  , pageMetaOgImage     = Nothing
  , pageMetaSwitchUrl   = Nothing
  , pageMetaExtraHead   = faqPageJsonLd woocommerceFaq <> serviceJsonLd
      "WooCommerce naar Shopify migratie"
      "Migratie van WooCommerce naar Shopify of Lightspeed: producten met variaties, klanten, orderhistorie, pagina's en SEO-redirects."
      woocommerceUrl
  }

woocommerceUrl :: Text
woocommerceUrl = "https://webwinkelverhuis.nl/migrate-woocommerce.html"

data MigratieKaart = MigratieKaart
  { kaartIcoon :: Text
  , kaartIcoonAlt :: Text
  , kaartTitel :: Text
  , kaartTekst :: Text
  }

migratieKaart :: MigratieKaart -> Html
migratieKaart kaart =
  H.li ! A.class_ "card" $ do
    H.img ! A.class_ "card-icon" ! A.src (toValue (kaartIcoon kaart))
          ! A.alt (toValue (kaartIcoonAlt kaart)) ! A.width "56" ! A.height "56"
    H.h3 (toHtml (kaartTitel kaart))
    H.p (toHtml (kaartTekst kaart))

migratieKaarten :: [MigratieKaart]
migratieKaarten =
  [ MigratieKaart "/icoon-producten.svg" "Doos met producten" "Producten & variaties"
      "Titels, beschrijvingen, prijzen, afbeeldingen, artikelnummers en voorraad. Variaties worden varianten van \233\233n Shopify-product, eigenschappen worden opties of metafields."
  , MigratieKaart "/icoon-redirects.svg" "Pijl die een nieuwe route neemt" "SEO-redirects"
      "Op Shopify krijgt elk product een nieuw webadres. Elke oude link sturen we met een 301-redirect door naar de juiste pagina."
  , MigratieKaart "/icoon-spaarpunten.svg" "Munt met ster" "Klanten & orderhistorie"
      "Klantaccounts en bestellingen gaan mee, zodat je oude bestellingen terug kunt vinden."
  , MigratieKaart "/icoon-categorieen.svg" "Hoofdproduct met subproducten als boomstructuur" "Categorie\235n & pagina's"
      "Je categorie\235n worden collecties met een menu. Pagina's zoals je verzendinformatie en voorwaarden zetten we over."
  , MigratieKaart "/icoon-bulk.svg" "Stapel dozen" "Wat nu in plugins zit"
      "We lopen je plugins met je langs: wat Shopify zelf al kan, waar een app voor nodig is en wat die kost, en wat je kunt missen."
  , MigratieKaart "/icoon-talen.svg" "Twee tekstballonnen" "Meerdere talen"
      "Vertaalde producten en categorie\235n koppelen we aan het origineel, zodat klanten je shop in hun eigen taal blijven zien."
  ]

woocommerceFaq :: [(FaqQuestion, FaqAnswer)]
woocommerceFaq =
  [ ( "Moet het per se Shopify worden?"
    , faqAnswerHtml $ do
        "Nee, we zitten niet vast aan \233\233n platform. Shopify past bij de meeste winkels die van het onderhoud af willen. Wil je naar Lightspeed, dan doen we dat ook, voor dezelfde prijs. Lees wel eerst "
        H.a ! A.href "/blog/ook-naar-lightspeed-verhuizen.html" $ "bij wie Lightspeed past en wat de nadelen zijn"
        "." )
  , ( "Verlies ik mijn Google-posities?"
    , faqAnswerText "Elke oude URL krijgt een 301-redirect, zodat je links en backlinks blijven werken. Google kan na elke grote sitewijziging tijdelijk schommelen; blijvend verlies komt meestal door ontbrekende redirects." )
  , ( "Wat gebeurt er met mijn e-mail en hosting?"
    , faqAnswerText "Veel WooCommerce-shops hebben hun e-mail in hetzelfde hostingpakket als de website. Zeg je hosting dus niet op voordat je mail ergens anders staat. We kijken dat vooraf met je na." )
  , ( "Kan mijn WordPress-blog blijven bestaan?"
    , faqAnswerText "Ja. Je artikelen kunnen mee naar de blog van Shopify, of je houdt WordPress voor je blog op een subdomein. In dat geval blijf je WordPress wel onderhouden." )
  , ( "Ik verkoop abonnementen via een plugin. Kan dat mee?"
    , faqAnswerText "Abonnementen kunnen op Shopify met een app. Of lopende incasso's mee kunnen, hangt af van je betaalprovider en die app. Dat zoeken we uit voordat je een offerte krijgt." )
  , ( "Kunnen mijn klanten met hun oude wachtwoord inloggen?"
    , faqAnswerText "Nee, Shopify accepteert om veiligheidsredenen geen wachtwoorden van andere platformen. De accounts gaan wel mee." )
  , ( "Hoe lang duurt een migratie?"
    , faqAnswerText "Voor een migratie naar Shopify is ongeveer een maand van start tot livegang de richttijd. Is er extra bouwwerk nodig, bijvoorbeeld voor een ander doelplatform, dan kan het langer duren. We spreken de planning af voordat je akkoord gaat met de offerte. Je huidige shop verkoopt in die tijd gewoon door." )
  ]
