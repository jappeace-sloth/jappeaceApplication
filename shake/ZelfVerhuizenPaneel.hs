{-# LANGUAGE OverloadedStrings #-}

-- | Zelf verhuizen op de landingspagina's. Kan de DIY-exporter het
-- platform van de pagina al uitlezen, dan staat hij als eigen prijskaart
-- naast de begeleide migratie ('doeHetZelfKaart'); anders kondigt een
-- paneel achter de "Te duur?"-knop hem aan met een nieuwsbrief-aanmelding.
-- Die post naar
-- POST /api/offerte met soort=nieuwsbrief en de landingspagina als
-- herkomst (megavid WebshopScanner.OfferteAanvraag): die logt elke
-- aanmelding durabel, mailt hem naar Jappie en zet de shop in de
-- outreach-ledger, zodat hij geen koude mail meer krijgt. Een gratis
-- mailadres (gmail en dergelijke) dat nog niet in de ledger staat, noemt
-- geen shop; dan meldt de notificatiemail dat het met de hand moet.
--
-- Decision: een eigen moduul in plaats van nog een blok in
-- 'WebwinkelTemplates', dat al ver over de 1000 regels zit.
module ZelfVerhuizenPaneel
  ( LandingsPagina(..)
  , ExporterStand(..)
  , exporterStand
  , exporterAanmeldUrl
  , ShopifyAppAvailability(..)
  , shopifyAppAvailability
  , shopifyAppPriceSentence
  , shopifyAppUrl
  , welkomstPunten
  , herkomstToken
  , teDuurKnop
  , doeHetZelfKaart
  , zelfVerhuizenPaneel
  ) where

import Data.Text (Text)
import Text.Blaze.Html5 (Html, (!))
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as A

import PageChrome (customAttribute, honeypotVeld, toHtml, toValue, vinkjeSvg)

-- | De pagina's met een prijskaart. De herkomst van een aanmelding laat
-- zien op welk platform winkeliers de migratie te duur vinden, en dus
-- voor welk platform de exporter eerst moet groeien.
data LandingsPagina
  = Homepagina
  | MijnWebwinkelPagina
  | CcvShopPagina
  | LightspeedPagina
  | MagentoPagina
  | ZilverCmsPagina
  | WooCommercePagina
  deriving (Bounded, Enum, Eq, Show)

-- | Wat het endpoint als herkomst logt; stabiel, want het staat in het
-- aanmeldingenlogboek.
herkomstToken :: LandingsPagina -> Text
herkomstToken pagina = case pagina of
  Homepagina -> "home"
  MijnWebwinkelPagina -> "mijnwebwinkel"
  CcvShopPagina -> "ccvshop"
  LightspeedPagina -> "lightspeed"
  MagentoPagina -> "magento"
  ZilverCmsPagina -> "zilvercms"
  WooCommercePagina -> "woocommerce"

-- | Waar de winkelier vandaan verhuist, zoals het in een zin past.
bronInZin :: LandingsPagina -> Text
bronInZin pagina = case pagina of
  Homepagina -> "je huidige webshop"
  MijnWebwinkelPagina -> "MijnWebwinkel"
  CcvShopPagina -> "CCV Shop"
  LightspeedPagina -> "Lightspeed"
  MagentoPagina -> "Magento"
  ZilverCmsPagina -> "ZilverCMS"
  WooCommercePagina -> "WooCommerce"

-- | Het anker werkt ook zonder JavaScript: dan staat het paneel open in
-- de pagina (zie 'zelfVerhuizenPaneel') en springt de link ernaartoe.
teDuurKnop :: Html
teDuurKnop =
  H.a ! A.href "#zelf-verhuizen" ! A.class_ "te-duur-knop" $ "Te duur?"

-- | Of de exporter het platform van een pagina al kan uitlezen. Waar hij
-- dat kan, staat hij als eigen kaart naast de begeleide migratie; elders
-- blijft het een aankondiging met nieuwsbrief achter "Te duur?".
data ExporterStand
  = ExporterBeschikbaar
  | ExporterBinnenkort
  deriving (Eq, Show)

exporterStand :: LandingsPagina -> ExporterStand
exporterStand pagina = case pagina of
  Homepagina -> ExporterBinnenkort
  MijnWebwinkelPagina -> ExporterBeschikbaar
  CcvShopPagina -> ExporterBinnenkort
  LightspeedPagina -> ExporterBinnenkort
  MagentoPagina -> ExporterBinnenkort
  ZilverCmsPagina -> ExporterBinnenkort
  WooCommercePagina -> ExporterBinnenkort

-- | De aanmelding van de exporter in megavid's klantenportaal. Een nieuwe
-- bezoeker heeft nog geen account, en de pagina linkt zelf door naar de
-- inlog.
--
-- Decision: geen utm-parameters op deze link. Het portaal laadt geen
-- gtag.js en leest ze dus niet; het meldt zijn gebeurtenissen vanaf de
-- server met de _ga- en sessiecookie van de site (megavid
-- Application.Ga4Meting), zodat ze al in de sessie van deze bezoeker
-- vallen. De klik zelf telt als exporter_klik
-- ('WebwinkelTemplates.ctaTrackScript').
exporterAanmeldUrl :: H.AttributeValue
exporterAanmeldUrl = "https://klanten.webwinkelverhuis.nl/exporter/registreren"

-- | The Webwinkelverhuis app's App Store listing. The app imports from
-- MijnWebwinkel only (megavid klanten.webwinkelverhuis.nl Readme, "De
-- Shopify-app"), so pages link to it through 'shopifyAppAvailability'.
shopifyAppUrl :: H.AttributeValue
shopifyAppUrl = "https://apps.shopify.com/webwinkelverhuis"

-- | Whether the App Store app can import from a page's platform.
data ShopifyAppAvailability
  = ShopifyAppListed
  | NoShopifyApp
  deriving (Eq, Show)

-- | The app's own price, from megavid Application.ShopifyApp.Pricing
-- (shopWelcomePoints, subscriptionPrice, the packs) and its App Store
-- listing; change it with those.
shopifyAppPriceSentence :: Text
shopifyAppPriceSentence =
  "Je begint met 100 gratis punten. Meer punten koop je per pakket, vanaf 100 punten voor \8364" <> "5. Zolang je punten koopt of gekochte punten gebruikt, loopt daarnaast een abonnement van \8364" <> "4,99 per 30 dagen, dat je in de app opzegt. Prijzen excl. btw."

shopifyAppAvailability :: LandingsPagina -> ShopifyAppAvailability
shopifyAppAvailability pagina = case pagina of
  Homepagina -> NoShopifyApp
  MijnWebwinkelPagina -> ShopifyAppListed
  CcvShopPagina -> NoShopifyApp
  LightspeedPagina -> NoShopifyApp
  MagentoPagina -> NoShopifyApp
  ZilverCmsPagina -> NoShopifyApp
  WooCommercePagina -> NoShopifyApp

-- | Megavid's welkomstsaldo en tarief (Application.CreditTarief), zoals de
-- pagina's ze beloven; verandert daar iets, dan hier ook. Megavid noemt
-- ze in het portaal punten, dus de site ook.
welkomstPunten :: Text
welkomstPunten = "100"

-- | How many products, with their old links, the welcome points pay for:
-- 5 points each in the app (megavid Application.ShopifyApp.Pricing,
-- itemPrice) and 4 plus 1 for the link file in the export
-- (Application.CreditTarief); change it with those.
freeProducts :: Text
freeProducts = "20"

-- | The card next to the guided migration, where the exporter can already
-- read the platform (Jappie, 11 Nov 2026: choose between doing it yourself
-- from 0 and the guided migration from 999). The product file is for
-- Shopify only; whoever moves elsewhere picks the card next to it.
doeHetZelfKaart :: LandingsPagina -> Html
doeHetZelfKaart pagina =
  H.div ! A.class_ "prijs-kaart" $ do
    H.p ! A.class_ "wat" $ "Doe-het-zelf migratie"
    H.p ! A.class_ "prijs" $ do
      H.preEscapedToHtml ("vanaf &euro;0 " :: Text)
      H.small "per export"
    H.ul $ do
      H.li $ toHtml ("Wij leveren je producten, orders en oude links uit " <> bronInZin pagina <> " als bestanden")
      H.li "Je importeert ze in Shopify en bouwt je winkel zelf op"
      H.li (diyCardPaymentBullet (shopifyAppAvailability pagina))
      H.li $ toHtml ("Je eerste " <> freeProducts <> " producten zijn gratis")
      H.li ! A.class_ "let-op" $ "Op eigen risico"
    diyCardButtons (shopifyAppAvailability pagina)
    H.p ! A.class_ "garantie" $ do
      H.preEscapedToHtml vinkjeSvg
      diyCardGuarantee (shopifyAppAvailability pagina)

diyCardButtons :: ShopifyAppAvailability -> Html
diyCardButtons availability = H.div ! A.class_ "prijs-knoppen" $ case availability of
  ShopifyAppListed -> do
    H.a ! A.href shopifyAppUrl ! A.class_ "cta-button" $ "Via Shopify-app"
    H.a ! A.href exporterAanmeldUrl ! A.class_ "cta-button-secondary" $ "Via CSV-export"
  NoShopifyApp ->
    H.a ! A.href exporterAanmeldUrl ! A.class_ "cta-button" $ "Probeer het gratis"

-- | Next to the app button the card leaves out "alleen": the app adds a
-- subscription once a shop buys points ('shopifyAppPriceSentence').
diyCardPaymentBullet :: ShopifyAppAvailability -> Html
diyCardPaymentBullet availability = case availability of
  ShopifyAppListed -> "Je betaalt voor wat je ophaalt"
  NoShopifyApp -> "Je betaalt alleen wat je ophaalt"

-- | Leaves out "geen abonnement" next to the app button, for the same reason
-- as 'diyCardPaymentBullet'.
diyCardGuarantee :: ShopifyAppAvailability -> Html
diyCardGuarantee availability = case availability of
  ShopifyAppListed -> " Geen offerte nodig"
  NoShopifyApp -> " Geen offerte of abonnement"

-- | Voor een pagina waar de exporter het platform nog niet kan uitlezen.
zelfVerhuizenPaneel :: LandingsPagina -> Html
zelfVerhuizenPaneel pagina = do
  H.dialog ! A.id "zelf-verhuizen" ! A.class_ "zelf-verhuizen-paneel"
           ! customAttribute "aria-labelledby" "zelf-verhuizen-kop" $ do
    H.form ! A.method "dialog" ! A.class_ "paneel-sluiten-form" $
      H.button ! A.class_ "paneel-sluiten" ! customAttribute "aria-label" "Sluiten" $ H.preEscapedToHtml ("&times;" :: Text)
    exporterAankondiging pagina
  -- Zonder JavaScript kan het paneel niet modaal openen; dan staat het
  -- gewoon in de pagina, waar de knop naartoe springt.
  H.noscript $ H.style ".zelf-verhuizen-paneel{display:block;position:static;width:auto;height:auto;max-height:none;margin:2rem auto 0;animation:none}.paneel-sluiten-form{display:none}"
  H.script $ H.preEscapedToHtml paneelScript

-- | De aanmelding post naar POST /api/offerte met soort=nieuwsbrief en
-- de landingspagina als herkomst; zie de moduulkop.
exporterAankondiging :: LandingsPagina -> Html
exporterAankondiging pagina = do
  H.p ! A.class_ "aankondiging-label" $ "Binnenkort"
  H.h2 ! A.id "zelf-verhuizen-kop" $ "Verhuizen voor een lager bedrag?"
  H.p "We werken aan een hulpmiddel waarmee je zelf je webshop kunt verhuizen."
  H.p $ toHtml ("Daarmee haal je de gegevens uit " <> bronInZin pagina <> " en zet je ze over naar je nieuwe webshop. Je betaalt alleen voor wat je verhuist, zonder offerte of abonnement.")
  H.p "Jij voert de verhuizing uit, in plaats van die aan ons uit te besteden. Zo bespaar je op de kosten."
  H.h3 "Hoor het als eerste"
  H.p "Meld je aan voor de nieuwsbrief. Je krijgt bericht zodra het hulpmiddel klaar is voor gebruik."
  H.form ! A.class_ "nieuwsbrief-formulier" ! A.action "/api/offerte" ! A.method "post" $ do
    H.label ! A.class_ "calc-field" $ do
      H.span ! A.class_ "calc-label" $ "Je e-mailadres"
      H.input ! A.type_ "email" ! A.name "email" ! A.required "required"
              ! A.autocomplete "email" ! A.placeholder "naam@voorbeeld.nl"
    H.input ! A.type_ "hidden" ! A.name "soort" ! A.value "nieuwsbrief"
    H.input ! A.type_ "hidden" ! A.name "herkomst" ! A.value (toValue (herkomstToken pagina))
    -- shop en bericht reizen mee omdat het endpoint ze verwacht; het
    -- bericht noemt de pagina ook, voor een endpoint dat herkomst nog
    -- niet kent.
    H.input ! A.type_ "hidden" ! A.name "shop" ! A.value ""
    H.input ! A.type_ "hidden" ! A.name "bericht"
            ! A.value (toValue ("Aanmelding nieuwsbrief via Te duur? op de " <> herkomstToken pagina <> "-pagina"))
    honeypotVeld
    H.button ! A.type_ "submit" ! A.class_ "cta-button" $ "Aanmelden"
  H.p ! A.class_ "paneel-noot" $ "Je ontvangt alleen nieuws over Webwinkelverhuis en dit nieuwe hulpmiddel. Afmelden kan altijd door op een nieuwsbrief te antwoorden."

-- | Opent het paneel modaal en sluit het bij een klik op de achtergrond.
-- Indrukken en loslaten moeten allebei buiten vallen: een sleep vanuit
-- het invoerveld telt anders als achtergrondklik. Alleen het paneel zelf
-- als doel telt, want een toetsenbord-klik op een knop heeft punt 0,0.
paneelScript :: Text
paneelScript =
  "(function(){var paneel=document.getElementById('zelf-verhuizen');"
    <> "var knop=document.querySelector('a.te-duur-knop');"
    <> "if(!paneel||!knop||typeof paneel.showModal!=='function')return;"
    <> "knop.addEventListener('click',function(gebeurtenis){gebeurtenis.preventDefault();paneel.showModal();"
    <> "if(window.gtag){gtag('event','te_duur_geopend');}});"
    <> "function buiten(gebeurtenis){if(gebeurtenis.target!==paneel)return false;"
    <> "var rand=paneel.getBoundingClientRect();"
    <> "return gebeurtenis.clientX<rand.left||gebeurtenis.clientX>rand.right"
    <> "||gebeurtenis.clientY<rand.top||gebeurtenis.clientY>rand.bottom;}"
    <> "var ingedruktBuiten=false;"
    <> "paneel.addEventListener('pointerdown',function(gebeurtenis){ingedruktBuiten=buiten(gebeurtenis);});"
    <> "paneel.addEventListener('click',function(gebeurtenis){"
    <> "if(ingedruktBuiten&&buiten(gebeurtenis)){paneel.close();}ingedruktBuiten=false;});"
    <> "})();"
