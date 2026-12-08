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
          H.p ! A.class_ "subtitle" $ "Meer tijd voor je winkel, minder werk aan updates. Wij verhuizen je WooCommerce-shop naar Shopify, met je producten, klanten en oude links. Je betaalt pas na een geslaagde verhuizing."
          H.a ! A.href "/scan.html" ! A.class_ "cta-button" $ "Beoordeel mijn webshop"
        H.img ! A.class_ "hero-image"
              ! A.src "/illustratie-ontsnappen.svg"
              ! A.alt "Illustratie van dozen die een bevroren webshop verlaten richting een zonnige nieuwe winkel"
              ! A.width "400" ! A.height "300"

    H.section ! A.class_ "for-who" ! A.id "what" $ do
      H.h2 "Wat we migreren"
      H.ul ! A.class_ "card-grid" $ mapM_ migratieKaart migratieKaarten

    -- Decision: snelheid als eerste argument (Jappie, 8 dec 2026:
    -- WooCommerce-winkeliers klagen er vaak over). De cijfers zijn het
    -- aandeel sites met een goede mobiele LCP: Shopify 12.622 van 13.384,
    -- WooCommerce 9.055 van 13.039. De tweede WooCommerce-mail
    -- (wooCommerceSpeedArgument in megavid) noemt dezelfde; wijzig ze
    -- samen. Geen belofte over Google-posities: daar telt snelheid
    -- nauwelijks mee.
    H.section ! A.class_ "about" ! A.id "snelheid" $ do
      H.h2 "Is je winkel traag?"
      H.p "Op een telefoon haalt 94% van de Shopify-winkels Googles norm voor laadtijd, tegen 69% van de WooCommerce-winkels. Snelle hosting zit bij Shopify in je abonnement."
      H.p $ do
        "Ook WooCommerce kan snel zijn, met goede hosting en niet te veel plugins. "
        H.a ! A.href "/scan.html" $ "Meet gratis hoe snel jouw winkel is"
        "."
      H.p $ H.small $ do
        "Bron: "
        H.a ! A.href "https://httparchive.org/reports/techreport/tech?tech=WooCommerce,Shopify&geo=Netherlands" $ "HTTP Archive"
        ", november 2026, gemeten bij Chrome-gebruikers in Nederland. De norm: bij minstens 75% van de bezoeken staat de belangrijkste inhoud binnen 2,5 seconde in beeld."

    -- Decision: de pagina zegt dat we ook naar WooCommerce verhuizen
    -- (Jappie, 8 dec 2026: "our service is about finding the best platform
    -- you could be on", afhankelijk van winkel en winkelier). Verzwijgen
    -- zou botsen met de rekenhulp en de blog, die het al aanbieden.
    H.section ! A.class_ "about" ! A.id "blijven-of-gaan" $ do
      H.h2 "Moet je wel weg bij WooCommerce?"
      H.p "Niet als het goed bij je past. Bouw je graag zelf aan je shop, of heb je functies nodig die Shopify niet biedt? Dan kan WooCommerce de betere keuze zijn. We verhuizen ook winkels n\225\225r WooCommerce."
      H.p "Wil je blijven, maar het onderhoud uitbesteden? Dat kan met een onderhoudscontract bij ons. Wil je minder technisch beheer, dan is Shopify het bekijken waard."
      H.p "Shopify werkt het platform zelf bij, maar is niet altijd goedkoper: je betaalt een abonnement en soms extra voor apps. We vergelijken vooraf wat beide opties jouw winkel kosten."
      H.p $ do
        "Meer lezen? Bekijk "
        H.a ! A.href "/blog/woocommerce-vs-shopify-welke-kies-je-na-mijnwebwinkel.html" $ "WooCommerce vs Shopify"
        " of "
        H.a ! A.href "/blog/shopify-checkout-aanpassen-wanneer-zelf-hosten-loont.html" $ "wanneer WooCommerce de betere keuze is"
        "."

    hoeHetWerktSectie
      [ HoeHetWerktStap "Testshop" "We zetten je gegevens over naar een testshop. Je huidige winkel blijft open."
      , HoeHetWerktStap "Wennen" "Je probeert de nieuwe shop rustig uit. Samen controleren we of alles werkt."
      , HoeHetWerktStap "Live" "Ben je er klaar voor? Dan koppelen we je domein aan de nieuwe shop."
      ]

    prijzen WooCommercePagina

    waaromViaOnsSectie WooCommercePagina
      (WaaromBeeld "/assets/beeld/stock-eigenaar-dozen.jpg"
        "Webshop-eigenaar met een stapel dozen in een lichte werkkamer"
        "1200" "1800")
      (H.div ! A.class_ "testimonials" $
        H.blockquote $
          H.p "Je verhuizing stopt niet bij producten kopi\235ren. We regelen ook je oude links, thema en betaalmethoden, en zoeken uit welke plugins je nog nodig hebt.")
      [ WaaromPunt "Geen risico" "Je betaalt pas na een succesvolle migratie."
      , WaaromPunt "SEO-behoud" "Elke oude link krijgt een 301-redirect en blijft werken."
      , WaaromPunt "Gecontroleerd" "Na afloop controleren we elke oude link en elk product."
      , WaaromPunt "Vaste prijs" "Geen uurtarief, je weet vooraf wat het kost."
      ]

    H.section ! A.class_ "about" $ do
      H.h2 "Veelgestelde vragen"
      H.div ! A.class_ "faq" $ mapM_ renderFaqItemCollapsible woocommerceFaq

    H.section ! A.class_ "final-cta" $ do
      H.h2 "Blijven of verhuizen?"
      H.p "We bekijken samen wat jouw winkel nodig heeft. Gratis en vrijblijvend."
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
      "Je producten gaan mee, inclusief variaties, foto's, prijzen, artikelnummers en voorraad."
  , MigratieKaart "/icoon-redirects.svg" "Pijl die een nieuwe route neemt" "SEO-redirects"
      "Oude links sturen bezoekers met een 301-redirect naar de juiste pagina."
  , MigratieKaart "/icoon-spaarpunten.svg" "Munt met ster" "Klanten & orderhistorie"
      "Klantaccounts en bestellingen gaan mee, zodat je oude bestellingen terug kunt vinden."
  , MigratieKaart "/icoon-categorieen.svg" "Hoofdproduct met subproducten als boomstructuur" "Categorie\235n & pagina's"
      "Je categorie\235n worden collecties met een menu. Ook je informatiepagina's gaan mee."
  , MigratieKaart "/icoon-bulk.svg" "Stapel dozen" "Wat nu in plugins zit"
      "Samen bepalen we welke functies je nodig hebt, welke apps ze vervangen en wat die kosten."
  , MigratieKaart "/icoon-talen.svg" "Twee tekstballonnen" "Meerdere talen"
      "Je vertaalde producten en categorie\235n gaan mee, zodat klanten in hun eigen taal blijven winkelen."
  ]

woocommerceFaq :: [(FaqQuestion, FaqAnswer)]
woocommerceFaq =
  [ ( "Moet het per se Shopify worden?"
    , faqAnswerHtml $ do
        "Nee. We adviseren wat bij je winkel past. Naar Lightspeed verhuizen kost hetzelfde. Lees "
        H.a ! A.href "/blog/ook-naar-lightspeed-verhuizen.html" $ "wanneer Lightspeed een goede keuze is"
        "." )
  , ( "Verlies ik mijn Google-posities?"
    , faqAnswerText "We sturen oude links door naar de juiste pagina. Dat helpt je vindbaarheid behouden, maar Google-posities kunnen na een verhuizing veranderen." )
  , ( "Wat gebeurt er met mijn e-mail en hosting?"
    , faqAnswerText "We controleren vooraf waar je mail draait. Zit die bij je hosting, zeg dat pakket dan pas op als je mail ergens anders staat." )
  , ( "Kan mijn WordPress-blog blijven bestaan?"
    , faqAnswerText "Ja. Je artikelen kunnen mee naar Shopify, of je houdt WordPress op een subdomein. Dan blijft WordPress-onderhoud nodig." )
  , ( "Ik verkoop abonnementen via een plugin. Kan dat mee?"
    , faqAnswerText "Shopify ondersteunt abonnementen via apps. Of je lopende incasso's mee kunnen, zoeken we met je betaalprovider en de gekozen app uit voor de offerte." )
  , ( "Kunnen mijn klanten met hun oude wachtwoord inloggen?"
    , faqAnswerText "Nee. De klantaccounts gaan mee, maar Shopify neemt de oude wachtwoorden niet over." )
  , ( "Hoe lang duurt een migratie?"
    , faqAnswerText "Naar Shopify: reken op ongeveer een maand. Extra bouwwerk, bijvoorbeeld voor een ander platform, kan langer duren. Je krijgt de planning voor je akkoord gaat. Je winkel blijft intussen open." )
  ]
