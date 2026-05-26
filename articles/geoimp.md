# Introduction to geoimputation

``` r

library(geoimp)
library(sf)
#> Linking to GEOS 3.12.1, GDAL 3.8.4, PROJ 9.4.0; sf_use_s2() is TRUE
library(giscoR)
```

- W1: Place of residence
- Q2: Please describe the place where you live
- Q62: How often do you use the internet to stay informed about
  politics?

``` r

synth
#>                internet_pol              place_cat                    location
#> 1           3-5 days a week Large city (> 100,000)                    Kruibeke
#> 2           6-7 days a week  City (50,000-100,000)                    Aarschot
#> 3           6-7 days a week    Town (5,000-50,000)                      Riemst
#> 4           3-5 days a week      Village (< 5,000)                       Silly
#> 5    Less than 1 day a week  City (50,000-100,000)                      Durbuy
#> 6           3-5 days a week    Town (5,000-50,000)                 La Louviere
#> 7           6-7 days a week Large city (> 100,000)               Komen-Waasten
#> 8                     Never    Town (5,000-50,000)                       Anhee
#> 9           3-5 days a week      Village (< 5,000)                    Nazareth
#> 10          6-7 days a week    Town (5,000-50,000)                    Gingelom
#> 11          6-7 days a week    Town (5,000-50,000)                         Mol
#> 12          6-7 days a week    Town (5,000-50,000)                      Tienen
#> 13          6-7 days a week  City (50,000-100,000)                    Zwevegem
#> 14   Less than 1 day a week    Town (5,000-50,000)                        Lier
#> 15          6-7 days a week  City (50,000-100,000)                      Wemmel
#> 16          3-5 days a week  City (50,000-100,000)                      Attert
#> 17          6-7 days a week  City (50,000-100,000)                    Merchtem
#> 18          1-2 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 19          3-5 days a week Large city (> 100,000)      Beveren (Sint-Niklaas)
#> 20          1-2 days a week Large city (> 100,000)                    Paliseul
#> 21          1-2 days a week    Town (5,000-50,000)                  Heuvelland
#> 22          6-7 days a week Large city (> 100,000)                    Walcourt
#> 23          6-7 days a week Large city (> 100,000)                      Ternat
#> 24          6-7 days a week    Town (5,000-50,000)                    Bouillon
#> 25          6-7 days a week    Town (5,000-50,000)                       Zemst
#> 26          6-7 days a week      Village (< 5,000)                      Deinze
#> 27          6-7 days a week    Town (5,000-50,000)                    Maldegem
#> 28          3-5 days a week  City (50,000-100,000)   Neufchateau (Neufchateau)
#> 29          1-2 days a week Large city (> 100,000)                         Aat
#> 30          6-7 days a week  City (50,000-100,000)                    Wetteren
#> 31          1-2 days a week  City (50,000-100,000)                  Sainte-Ode
#> 32          3-5 days a week  City (50,000-100,000)             's Gravenbrakel
#> 33   Less than 1 day a week Large city (> 100,000)                   Kortemark
#> 34          6-7 days a week Large city (> 100,000)                    Oostkamp
#> 35          3-5 days a week Large city (> 100,000)                     Brussel
#> 36          6-7 days a week Large city (> 100,000)                 Denderleeuw
#> 37          6-7 days a week  City (50,000-100,000)                   Ruiselede
#> 38          6-7 days a week    Town (5,000-50,000)                       Ieper
#> 39          1-2 days a week    Town (5,000-50,000)                       Ranst
#> 40   Less than 1 day a week Large city (> 100,000)                        Luik
#> 41          3-5 days a week Large city (> 100,000)                  Grimbergen
#> 42          3-5 days a week Large city (> 100,000)                     Waregem
#> 43          6-7 days a week Large city (> 100,000)                    Aarschot
#> 44          6-7 days a week Large city (> 100,000)                     Seraing
#> 45          6-7 days a week Large city (> 100,000)                  Courcelles
#> 46          3-5 days a week Large city (> 100,000)                  Buggenhout
#> 47                    Never Large city (> 100,000)                   Merelbeke
#> 48          6-7 days a week Large city (> 100,000)                  Brasschaat
#> 49          6-7 days a week Large city (> 100,000)                       Herve
#> 50          6-7 days a week      Village (< 5,000)                       Ieper
#> 51          6-7 days a week  City (50,000-100,000)                    Chatelet
#> 52          6-7 days a week  City (50,000-100,000)     Halle (Halle-Vilvoorde)
#> 53   Less than 1 day a week  City (50,000-100,000)                   Beauraing
#> 54          6-7 days a week    Town (5,000-50,000)                    Merchtem
#> 55          6-7 days a week    Town (5,000-50,000)                        Geel
#> 56          6-7 days a week  City (50,000-100,000)                     Beersel
#> 57          6-7 days a week    Town (5,000-50,000)                    Stabroek
#> 58   Less than 1 day a week Large city (> 100,000)                     Evergem
#> 59          6-7 days a week Large city (> 100,000)                   Anthisnes
#> 60          6-7 days a week Large city (> 100,000)                       Waver
#> 61          6-7 days a week Large city (> 100,000)                    De Pinte
#> 62          6-7 days a week Large city (> 100,000)                      Bergen
#> 63          3-5 days a week    Town (5,000-50,000)         Court-Saint-Etienne
#> 64          6-7 days a week  City (50,000-100,000)                      Manage
#> 65          6-7 days a week  City (50,000-100,000)                    Assenede
#> 66          6-7 days a week Large city (> 100,000)                  Orp-Jauche
#> 67          6-7 days a week    Town (5,000-50,000)                      Chimay
#> 68          1-2 days a week    Town (5,000-50,000)                      Durbuy
#> 69          6-7 days a week Large city (> 100,000)                      Rebecq
#> 70          6-7 days a week    Town (5,000-50,000)                Sint-Truiden
#> 71          1-2 days a week    Town (5,000-50,000)          Jemeppe-sur-Sambre
#> 72          3-5 days a week    Town (5,000-50,000)                     Zoersel
#> 73          6-7 days a week Large city (> 100,000)            Chaumont-Gistoux
#> 74          6-7 days a week Large city (> 100,000)         Sint-Jans-Molenbeek
#> 75          6-7 days a week  City (50,000-100,000)                       Putte
#> 76          6-7 days a week Large city (> 100,000)                       Meise
#> 77          6-7 days a week    Town (5,000-50,000)                      Nijvel
#> 78          6-7 days a week Large city (> 100,000)                Knokke-Heist
#> 79          3-5 days a week Large city (> 100,000)                     Torhout
#> 80   Less than 1 day a week    Town (5,000-50,000)                        Dour
#> 81          6-7 days a week    Town (5,000-50,000)                    Zwevegem
#> 82          1-2 days a week  City (50,000-100,000)                       Diest
#> 83          6-7 days a week Large city (> 100,000)                Hamont-Achel
#> 84          6-7 days a week Large city (> 100,000)                    Stoumont
#> 85          6-7 days a week  City (50,000-100,000)                   Wommelgem
#> 86          1-2 days a week    Town (5,000-50,000)                Destelbergen
#> 87          6-7 days a week  City (50,000-100,000)                    Bouillon
#> 88   Less than 1 day a week      Village (< 5,000)                   Anderlues
#> 89          1-2 days a week Large city (> 100,000)       Langemark-Poelkapelle
#> 90          6-7 days a week    Town (5,000-50,000)                    Zedelgem
#> 91   Less than 1 day a week Large city (> 100,000)                      Ternat
#> 92          6-7 days a week Large city (> 100,000)                      Aalter
#> 93          1-2 days a week    Town (5,000-50,000)                    Aarschot
#> 94          6-7 days a week    Town (5,000-50,000)                Knokke-Heist
#> 95          6-7 days a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 96          6-7 days a week      Village (< 5,000)                      Manage
#> 97          3-5 days a week Large city (> 100,000)                     Jurbise
#> 98          6-7 days a week Large city (> 100,000)                   Harelbeke
#> 99          6-7 days a week Large city (> 100,000)                     Beernem
#> 100         6-7 days a week    Town (5,000-50,000)          Mont-Saint-Guibert
#> 101  Less than 1 day a week    Town (5,000-50,000)                      Gavere
#> 102  Less than 1 day a week  City (50,000-100,000)           Puurs-Sint-Amands
#> 103         3-5 days a week  City (50,000-100,000)                Oud-Turnhout
#> 104         1-2 days a week Large city (> 100,000)                    Nassogne
#> 105         3-5 days a week    Town (5,000-50,000)                  Oudsbergen
#> 106         6-7 days a week Large city (> 100,000)                   Honnelles
#> 107         1-2 days a week Large city (> 100,000)                     Rendeux
#> 108         6-7 days a week  City (50,000-100,000)                      Haacht
#> 109         6-7 days a week    Town (5,000-50,000)                  Oosterzele
#> 110         6-7 days a week Large city (> 100,000)                       Balen
#> 111         1-2 days a week Large city (> 100,000)                   Poperinge
#> 112  Less than 1 day a week Large city (> 100,000)                    Roosdaal
#> 113         1-2 days a week    Town (5,000-50,000)                   Vilvoorde
#> 114         1-2 days a week Large city (> 100,000)                   Viroinval
#> 115         6-7 days a week Large city (> 100,000)              Geraardsbergen
#> 116         6-7 days a week    Town (5,000-50,000)                   Charleroi
#> 117         6-7 days a week Large city (> 100,000)                  Wachtebeke
#> 118         6-7 days a week Large city (> 100,000)                  Houffalize
#> 119         6-7 days a week      Village (< 5,000)                     Kinrooi
#> 120         6-7 days a week    Town (5,000-50,000)                       Ieper
#> 121  Less than 1 day a week      Village (< 5,000)                    Messancy
#> 122         6-7 days a week  City (50,000-100,000)                Destelbergen
#> 123         6-7 days a week    Town (5,000-50,000)                      Ninove
#> 124         6-7 days a week  City (50,000-100,000)                    Affligem
#> 125         6-7 days a week Large city (> 100,000)                      Oupeye
#> 126         6-7 days a week    Town (5,000-50,000)                       Libin
#> 127         6-7 days a week Large city (> 100,000)          Sint-Pieters-Leeuw
#> 128         1-2 days a week    Town (5,000-50,000)                       Ukkel
#> 129         3-5 days a week Large city (> 100,000)                         Mol
#> 130         3-5 days a week  City (50,000-100,000)                      Perwez
#> 131         6-7 days a week Large city (> 100,000)                       Retie
#> 132         6-7 days a week  City (50,000-100,000)                       Libin
#> 133         6-7 days a week  City (50,000-100,000)                        Hoei
#> 134                   Never    Town (5,000-50,000)                      Celles
#> 135         1-2 days a week    Town (5,000-50,000)                      Nijlen
#> 136         6-7 days a week Large city (> 100,000)                       Namen
#> 137         6-7 days a week  City (50,000-100,000)                      Deinze
#> 138  Less than 1 day a week      Village (< 5,000)                      Attert
#> 139         6-7 days a week Large city (> 100,000)                   Bullingen
#> 140         6-7 days a week Large city (> 100,000)                      Duffel
#> 141         6-7 days a week Large city (> 100,000)                   Terhulpen
#> 142         1-2 days a week      Village (< 5,000)                       Diest
#> 143         1-2 days a week  City (50,000-100,000)                      Elsene
#> 144  Less than 1 day a week Large city (> 100,000)                    Verviers
#> 145  Less than 1 day a week  City (50,000-100,000)                     Genappe
#> 146         6-7 days a week Large city (> 100,000)               Hechtel-Eksel
#> 147         6-7 days a week Large city (> 100,000)                    Tervuren
#> 148         6-7 days a week Large city (> 100,000)        Saint-Nicolas (Luik)
#> 149         6-7 days a week  City (50,000-100,000)                       Thuin
#> 150  Less than 1 day a week Large city (> 100,000)                    Hooglede
#> 151         6-7 days a week    Town (5,000-50,000)                   Ruiselede
#> 152         6-7 days a week Large city (> 100,000)      Beveren (Sint-Niklaas)
#> 153         3-5 days a week  City (50,000-100,000)                 Eigenbrakel
#> 154         1-2 days a week      Village (< 5,000)                    Deerlijk
#> 155         1-2 days a week Large city (> 100,000)         Court-Saint-Etienne
#> 156  Less than 1 day a week Large city (> 100,000)              Saint-Ghislain
#> 157         6-7 days a week Large city (> 100,000)                      Blegny
#> 158         6-7 days a week Large city (> 100,000)                        Gent
#> 159  Less than 1 day a week    Town (5,000-50,000)                     Waregem
#> 160         6-7 days a week Large city (> 100,000)                     Doornik
#> 161         6-7 days a week Large city (> 100,000)                      Bilzen
#> 162         1-2 days a week      Village (< 5,000)                      Beerse
#> 163  Less than 1 day a week Large city (> 100,000)                      Durbuy
#> 164         6-7 days a week    Town (5,000-50,000)                  Estaimpuis
#> 165         6-7 days a week  City (50,000-100,000)              Aiseau-Presles
#> 166         6-7 days a week    Town (5,000-50,000)                      Raeren
#> 167         6-7 days a week Large city (> 100,000)                    Tongeren
#> 168         6-7 days a week  City (50,000-100,000)                       Eeklo
#> 169         6-7 days a week Large city (> 100,000)                 Dendermonde
#> 170         6-7 days a week Large city (> 100,000)                    Tervuren
#> 171         3-5 days a week      Village (< 5,000)                    Stavelot
#> 172         1-2 days a week    Town (5,000-50,000)                        Amay
#> 173         6-7 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 174         6-7 days a week Large city (> 100,000)                       Silly
#> 175         1-2 days a week Large city (> 100,000)                    Koksijde
#> 176         6-7 days a week  City (50,000-100,000)                    Meerhout
#> 177         6-7 days a week Large city (> 100,000)                 La Louviere
#> 178         3-5 days a week Large city (> 100,000)                     Lokeren
#> 179         6-7 days a week  City (50,000-100,000)                  Daverdisse
#> 180         6-7 days a week    Town (5,000-50,000)                      Nijvel
#> 181         6-7 days a week Large city (> 100,000)                        Peer
#> 182         3-5 days a week  City (50,000-100,000)                     Maaseik
#> 183         6-7 days a week  City (50,000-100,000)                   Kortessem
#> 184         6-7 days a week    Town (5,000-50,000)                    Zedelgem
#> 185         3-5 days a week Large city (> 100,000)                    Zottegem
#> 186         1-2 days a week Large city (> 100,000)                     Seneffe
#> 187  Less than 1 day a week    Town (5,000-50,000)              Steenokkerzeel
#> 188         6-7 days a week Large city (> 100,000)                       Putte
#> 189         3-5 days a week  City (50,000-100,000)                     Maaseik
#> 190         6-7 days a week Large city (> 100,000)                    Peruwelz
#> 191         6-7 days a week  City (50,000-100,000)                    Soumagne
#> 192  Less than 1 day a week  City (50,000-100,000)         Hamme (Dendermonde)
#> 193         6-7 days a week Large city (> 100,000)                  Tenneville
#> 194         6-7 days a week  City (50,000-100,000)                         Aat
#> 195         6-7 days a week Large city (> 100,000)                   Momignies
#> 196         6-7 days a week Large city (> 100,000)                        Asse
#> 197         3-5 days a week Large city (> 100,000)                     Laakdal
#> 198         6-7 days a week Large city (> 100,000)                Sint-Truiden
#> 199         6-7 days a week    Town (5,000-50,000)                       Eeklo
#> 200         6-7 days a week Large city (> 100,000)                       Gooik
#> 201         6-7 days a week Large city (> 100,000)                       Herve
#> 202         6-7 days a week    Town (5,000-50,000)               Vaux-sur-Sure
#> 203         3-5 days a week Large city (> 100,000)                     Doornik
#> 204  Less than 1 day a week  City (50,000-100,000)       Scherpenheuvel-Zichem
#> 205         6-7 days a week      Village (< 5,000)                    Walcourt
#> 206         6-7 days a week Large city (> 100,000)                    Maldegem
#> 207         6-7 days a week Large city (> 100,000)                    Zedelgem
#> 208         3-5 days a week Large city (> 100,000)                     Dilbeek
#> 209         6-7 days a week  City (50,000-100,000)                        Geel
#> 210         3-5 days a week      Village (< 5,000)                      Bergen
#> 211         6-7 days a week Large city (> 100,000)                      Pittem
#> 212         3-5 days a week  City (50,000-100,000)                      Tienen
#> 213         6-7 days a week    Town (5,000-50,000)                       Eupen
#> 214         6-7 days a week    Town (5,000-50,000)                      Ouffet
#> 215         3-5 days a week Large city (> 100,000)                        Luik
#> 216         6-7 days a week    Town (5,000-50,000)                 Erquelinnes
#> 217         6-7 days a week    Town (5,000-50,000)               Profondeville
#> 218  Less than 1 day a week    Town (5,000-50,000)            Chaumont-Gistoux
#> 219         6-7 days a week    Town (5,000-50,000)             Fosses-la-Ville
#> 220         1-2 days a week  City (50,000-100,000)                      Durbuy
#> 221  Less than 1 day a week Large city (> 100,000)                  Kortenberg
#> 222         1-2 days a week Large city (> 100,000)                   Momignies
#> 223         6-7 days a week Large city (> 100,000)                      Tienen
#> 224         1-2 days a week Large city (> 100,000)                       Oerle
#> 225         6-7 days a week Large city (> 100,000)                        Gent
#> 226         3-5 days a week Large city (> 100,000)                    Borgworm
#> 227         6-7 days a week  City (50,000-100,000)                   Merelbeke
#> 228         1-2 days a week  City (50,000-100,000)                      Rebecq
#> 229         6-7 days a week  City (50,000-100,000)                    Gembloux
#> 230         6-7 days a week  City (50,000-100,000)                    Vielsalm
#> 231         3-5 days a week    Town (5,000-50,000)            Sint-Gillis-Waas
#> 232         6-7 days a week    Town (5,000-50,000)                     Seneffe
#> 233  Less than 1 day a week    Town (5,000-50,000)                        Ohey
#> 234         6-7 days a week    Town (5,000-50,000)                    Tongeren
#> 235         3-5 days a week Large city (> 100,000)                  Grimbergen
#> 236         1-2 days a week  City (50,000-100,000)                    Maldegem
#> 237         6-7 days a week Large city (> 100,000)                   Merelbeke
#> 238         6-7 days a week  City (50,000-100,000)         Frasnes-lez-Anvaing
#> 239         6-7 days a week Large city (> 100,000)                        Luik
#> 240         6-7 days a week Large city (> 100,000)                   Poperinge
#> 241         6-7 days a week    Town (5,000-50,000)        Houthalen-Helchteren
#> 242         6-7 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 243         6-7 days a week Large city (> 100,000)                        Boom
#> 244         6-7 days a week Large city (> 100,000)                  Oudsbergen
#> 245         1-2 days a week Large city (> 100,000)                  Keerbergen
#> 246         6-7 days a week  City (50,000-100,000)          Jemeppe-sur-Sambre
#> 247         3-5 days a week    Town (5,000-50,000)                      Ninove
#> 248  Less than 1 day a week Large city (> 100,000)               Froidchapelle
#> 249         6-7 days a week Large city (> 100,000)                   Havelange
#> 250         6-7 days a week  City (50,000-100,000)                       Namen
#> 251         6-7 days a week Large city (> 100,000)                      Virton
#> 252         6-7 days a week    Town (5,000-50,000)                     Lanaken
#> 253         6-7 days a week    Town (5,000-50,000)                      Zinnik
#> 254  Less than 1 day a week    Town (5,000-50,000)          Kapelle-op-den-Bos
#> 255         6-7 days a week    Town (5,000-50,000)                Oud-Heverlee
#> 256         6-7 days a week    Town (5,000-50,000)                 Hoogstraten
#> 257         3-5 days a week Large city (> 100,000)                        Gent
#> 258         6-7 days a week Large city (> 100,000)            Sint-Gillis-Waas
#> 259         6-7 days a week Large city (> 100,000)                     Maaseik
#> 260  Less than 1 day a week    Town (5,000-50,000)                   Kasterlee
#> 261         3-5 days a week  City (50,000-100,000)                   Ramillies
#> 262         1-2 days a week Large city (> 100,000)                    Aywaille
#> 263         3-5 days a week Large city (> 100,000)                     Fleurus
#> 264         6-7 days a week Large city (> 100,000)               Froidchapelle
#> 265  Less than 1 day a week    Town (5,000-50,000)                      Laarne
#> 266  Less than 1 day a week    Town (5,000-50,000)                 Tielt-Winge
#> 267         6-7 days a week Large city (> 100,000)                 Ecaussinnes
#> 268         6-7 days a week    Town (5,000-50,000)                    De Pinte
#> 269         6-7 days a week Large city (> 100,000)                  Anderlecht
#> 270         6-7 days a week    Town (5,000-50,000)                    Zwevegem
#> 271         6-7 days a week Large city (> 100,000)                      Hamoir
#> 272         6-7 days a week    Town (5,000-50,000)                     Brussel
#> 273         1-2 days a week Large city (> 100,000)                   Antwerpen
#> 274         6-7 days a week Large city (> 100,000)                        Luik
#> 275         6-7 days a week  City (50,000-100,000)                    Burdinne
#> 276         6-7 days a week Large city (> 100,000)            Leuze-en-Hainaut
#> 277         6-7 days a week    Town (5,000-50,000)                     Malmedy
#> 278  Less than 1 day a week    Town (5,000-50,000)                   Ramillies
#> 279         6-7 days a week  City (50,000-100,000)                        Gent
#> 280         1-2 days a week  City (50,000-100,000)                      Veurne
#> 281         6-7 days a week      Village (< 5,000)                       Gooik
#> 282         3-5 days a week    Town (5,000-50,000)                 Zwijndrecht
#> 283  Less than 1 day a week    Town (5,000-50,000)                    Soumagne
#> 284         6-7 days a week    Town (5,000-50,000)                        Luik
#> 285         6-7 days a week Large city (> 100,000)                     Seraing
#> 286         6-7 days a week  City (50,000-100,000)                   Sombreffe
#> 287         3-5 days a week  City (50,000-100,000)                     Herstal
#> 288         3-5 days a week    Town (5,000-50,000)                    Kortrijk
#> 289  Less than 1 day a week    Town (5,000-50,000)                   Drogenbos
#> 290         6-7 days a week Large city (> 100,000)                  Sankt Vith
#> 291         6-7 days a week    Town (5,000-50,000)                     Kontich
#> 292         6-7 days a week Large city (> 100,000)                      Nijvel
#> 293         6-7 days a week    Town (5,000-50,000)                      Brugge
#> 294         6-7 days a week Large city (> 100,000)                     Lanaken
#> 295         6-7 days a week Large city (> 100,000)                      Lessen
#> 296         6-7 days a week Large city (> 100,000)                     Andenne
#> 297         1-2 days a week    Town (5,000-50,000)                   Beauraing
#> 298         6-7 days a week Large city (> 100,000)                      Brugge
#> 299         6-7 days a week Large city (> 100,000)             Wezembeek-Oppem
#> 300         6-7 days a week    Town (5,000-50,000)                Sint-Truiden
#> 301         6-7 days a week Large city (> 100,000)                     Genappe
#> 302         6-7 days a week    Town (5,000-50,000)                       Evere
#> 303         6-7 days a week    Town (5,000-50,000)                    Walcourt
#> 304         1-2 days a week  City (50,000-100,000)                  Bernissart
#> 305         3-5 days a week Large city (> 100,000)              Steenokkerzeel
#> 306         6-7 days a week Large city (> 100,000)                      Ninove
#> 307         6-7 days a week  City (50,000-100,000)                 Sambreville
#> 308         1-2 days a week    Town (5,000-50,000)                       Jette
#> 309         3-5 days a week      Village (< 5,000)                   Oudenburg
#> 310         3-5 days a week    Town (5,000-50,000)                     Andenne
#> 311         3-5 days a week    Town (5,000-50,000)                     Schoten
#> 312         3-5 days a week    Town (5,000-50,000)                  Bernissart
#> 313         6-7 days a week    Town (5,000-50,000)                      Perwez
#> 314         6-7 days a week Large city (> 100,000)                 La Louviere
#> 315         6-7 days a week Large city (> 100,000)                     Jabbeke
#> 316         6-7 days a week Large city (> 100,000)                       Retie
#> 317         6-7 days a week    Town (5,000-50,000)                       Rumes
#> 318  Less than 1 day a week Large city (> 100,000)           Heist-op-den-Berg
#> 319         6-7 days a week  City (50,000-100,000)                       Herve
#> 320         6-7 days a week    Town (5,000-50,000)                       Damme
#> 321         6-7 days a week Large city (> 100,000)           Vresse-sur-Semois
#> 322         6-7 days a week Large city (> 100,000)                   Terhulpen
#> 323         6-7 days a week Large city (> 100,000)                      Nijlen
#> 324         6-7 days a week Large city (> 100,000)                      Deinze
#> 325         1-2 days a week    Town (5,000-50,000)                   Drogenbos
#> 326         6-7 days a week    Town (5,000-50,000)                      Brugge
#> 327         6-7 days a week Large city (> 100,000)                  Daverdisse
#> 328         6-7 days a week Large city (> 100,000)                    Kortrijk
#> 329         3-5 days a week    Town (5,000-50,000)                      Ninove
#> 330         6-7 days a week    Town (5,000-50,000)                       Oerle
#> 331         6-7 days a week    Town (5,000-50,000)                        Pecq
#> 332         6-7 days a week Large city (> 100,000)                    Zwevegem
#> 333         6-7 days a week    Town (5,000-50,000)                   Wasseiges
#> 334         6-7 days a week Large city (> 100,000)                     Marchin
#> 335         6-7 days a week    Town (5,000-50,000)                     Doornik
#> 336         6-7 days a week Large city (> 100,000)                       Zemst
#> 337         6-7 days a week Large city (> 100,000)                   Vorselaar
#> 338         6-7 days a week Large city (> 100,000)                      Bilzen
#> 339         6-7 days a week    Town (5,000-50,000)                     Lontzen
#> 340         6-7 days a week      Village (< 5,000)                       Habay
#> 341         6-7 days a week    Town (5,000-50,000)                    Flemalle
#> 342         6-7 days a week  City (50,000-100,000)  Machelen (Halle-Vilvoorde)
#> 343         6-7 days a week Large city (> 100,000)                    Ichtegem
#> 344  Less than 1 day a week    Town (5,000-50,000)                      Haacht
#> 345         6-7 days a week Large city (> 100,000)           Heist-op-den-Berg
#> 346         6-7 days a week Large city (> 100,000)                       Herve
#> 347         1-2 days a week    Town (5,000-50,000)                      Jalhay
#> 348         6-7 days a week  City (50,000-100,000)                Oostrozebeke
#> 349  Less than 1 day a week  City (50,000-100,000)                    Lievegem
#> 350         6-7 days a week  City (50,000-100,000)                       Namen
#> 351         6-7 days a week  City (50,000-100,000)                Beyne-Heusay
#> 352         1-2 days a week    Town (5,000-50,000)                     Gedinne
#> 353         3-5 days a week Large city (> 100,000)                      Bornem
#> 354         3-5 days a week    Town (5,000-50,000)                Maasmechelen
#> 355         6-7 days a week Large city (> 100,000)                     Schilde
#> 356         6-7 days a week      Village (< 5,000)                      Wellin
#> 357         6-7 days a week Large city (> 100,000)                     Hannuit
#> 358  Less than 1 day a week Large city (> 100,000)                       Meise
#> 359  Less than 1 day a week  City (50,000-100,000)     Halle (Halle-Vilvoorde)
#> 360         1-2 days a week    Town (5,000-50,000)                    Borgloon
#> 361         6-7 days a week Large city (> 100,000)                   Charleroi
#> 362         1-2 days a week    Town (5,000-50,000)        Sint-Katelijne-Waver
#> 363         6-7 days a week    Town (5,000-50,000)                    Aywaille
#> 364         1-2 days a week Large city (> 100,000)                     Dilbeek
#> 365         6-7 days a week Large city (> 100,000)                     Chastre
#> 366                   Never    Town (5,000-50,000)                     Doornik
#> 367         6-7 days a week    Town (5,000-50,000)                    Aarschot
#> 368         6-7 days a week      Village (< 5,000)                       Evere
#> 369         1-2 days a week Large city (> 100,000)                Oud-Turnhout
#> 370         6-7 days a week    Town (5,000-50,000)                    Kaprijke
#> 371  Less than 1 day a week      Village (< 5,000)                    Turnhout
#> 372         6-7 days a week Large city (> 100,000)             Fosses-la-Ville
#> 373         6-7 days a week Large city (> 100,000)               Baarle-Hertog
#> 374         6-7 days a week    Town (5,000-50,000)                    Koksijde
#> 375  Less than 1 day a week Large city (> 100,000)                       Meise
#> 376  Less than 1 day a week Large city (> 100,000)               Philippeville
#> 377         3-5 days a week  City (50,000-100,000)                    Borgloon
#> 378         3-5 days a week Large city (> 100,000)                        Asse
#> 379         1-2 days a week  City (50,000-100,000)                     Laakdal
#> 380         6-7 days a week Large city (> 100,000)                    Stoumont
#> 381         6-7 days a week  City (50,000-100,000)                       Quevy
#> 382         6-7 days a week Large city (> 100,000)            Wortegem-Petegem
#> 383         6-7 days a week    Town (5,000-50,000)                    Mechelen
#> 384  Less than 1 day a week    Town (5,000-50,000)                        Pecq
#> 385         1-2 days a week Large city (> 100,000)               Boortmeerbeek
#> 386         6-7 days a week Large city (> 100,000)                        Ohey
#> 387         6-7 days a week Large city (> 100,000)                    Oostende
#> 388         6-7 days a week    Town (5,000-50,000)                     Lebbeke
#> 389         1-2 days a week Large city (> 100,000)                  Brasschaat
#> 390         6-7 days a week Large city (> 100,000)                      Bergen
#> 391         1-2 days a week    Town (5,000-50,000)                    Nassogne
#> 392         6-7 days a week Large city (> 100,000)              Dilsen-Stokkem
#> 393         6-7 days a week Large city (> 100,000)                   Poperinge
#> 394         6-7 days a week Large city (> 100,000)            Sint-Gillis-Waas
#> 395         6-7 days a week Large city (> 100,000)                   Charleroi
#> 396         6-7 days a week    Town (5,000-50,000)                      Virton
#> 397         3-5 days a week    Town (5,000-50,000)                    Westerlo
#> 398         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 399         6-7 days a week Large city (> 100,000)  Ottignies-Louvain-la-Neuve
#> 400         1-2 days a week Large city (> 100,000)                  Butgenbach
#> 401         6-7 days a week  City (50,000-100,000)                     Leglise
#> 402         6-7 days a week    Town (5,000-50,000)                      Esneux
#> 403         1-2 days a week Large city (> 100,000)               Tielt (Tielt)
#> 404         1-2 days a week Large city (> 100,000)                    Floreffe
#> 405         1-2 days a week Large city (> 100,000)              Geraardsbergen
#> 406  Less than 1 day a week Large city (> 100,000)                      Graven
#> 407         6-7 days a week Large city (> 100,000)                     Jurbise
#> 408         3-5 days a week Large city (> 100,000)                        Gent
#> 409         3-5 days a week Large city (> 100,000)                     Herzele
#> 410         6-7 days a week  City (50,000-100,000)                       Thuin
#> 411  Less than 1 day a week    Town (5,000-50,000)                Maasmechelen
#> 412         6-7 days a week Large city (> 100,000)                     Aubange
#> 413  Less than 1 day a week Large city (> 100,000)                Oostrozebeke
#> 414         6-7 days a week  City (50,000-100,000)                       Essen
#> 415         6-7 days a week  City (50,000-100,000)                        Bree
#> 416         6-7 days a week Large city (> 100,000)                     Malmedy
#> 417         6-7 days a week    Town (5,000-50,000)                      Durbuy
#> 418         3-5 days a week    Town (5,000-50,000)               Chaudfontaine
#> 419         6-7 days a week  City (50,000-100,000)                   Lochristi
#> 420         1-2 days a week    Town (5,000-50,000)                   Antwerpen
#> 421         6-7 days a week    Town (5,000-50,000)                    Beaumont
#> 422         3-5 days a week Large city (> 100,000)                     Ardooie
#> 423         1-2 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 424         6-7 days a week Large city (> 100,000)                    Merchtem
#> 425         6-7 days a week Large city (> 100,000)                    Walcourt
#> 426         3-5 days a week Large city (> 100,000)                     Hoeselt
#> 427         6-7 days a week Large city (> 100,000)                    Haaltert
#> 428         6-7 days a week    Town (5,000-50,000)                   Rotselaar
#> 429         6-7 days a week Large city (> 100,000)                        Genk
#> 430         6-7 days a week  City (50,000-100,000)                     Laakdal
#> 431         6-7 days a week Large city (> 100,000)                    Beaumont
#> 432         3-5 days a week  City (50,000-100,000)                        Lens
#> 433         6-7 days a week Large city (> 100,000)          Sint-Martens-Latem
#> 434         6-7 days a week Large city (> 100,000)                 Florenville
#> 435         6-7 days a week Large city (> 100,000)                      Lommel
#> 436  Less than 1 day a week Large city (> 100,000)                  Kortenaken
#> 437         6-7 days a week    Town (5,000-50,000)                    Verviers
#> 438         6-7 days a week Large city (> 100,000)                     Beloeil
#> 439         1-2 days a week Large city (> 100,000)                   Antwerpen
#> 440         6-7 days a week    Town (5,000-50,000)                    Lievegem
#> 441         6-7 days a week    Town (5,000-50,000)                      Brecht
#> 442  Less than 1 day a week Large city (> 100,000)                      Durbuy
#> 443         1-2 days a week    Town (5,000-50,000)             Moerbeke (Gent)
#> 444         6-7 days a week  City (50,000-100,000)                        Genk
#> 445  Less than 1 day a week Large city (> 100,000)                Burg-Reuland
#> 446         6-7 days a week    Town (5,000-50,000)          Thimister-Clermont
#> 447                   Never    Town (5,000-50,000)                    Wevelgem
#> 448         6-7 days a week Large city (> 100,000)                    Beringen
#> 449         6-7 days a week    Town (5,000-50,000)                       Rumst
#> 450         6-7 days a week    Town (5,000-50,000)                       Itter
#> 451                   Never Large city (> 100,000)                    Chievres
#> 452         1-2 days a week  City (50,000-100,000)                       Diest
#> 453         6-7 days a week Large city (> 100,000)                        Lede
#> 454         6-7 days a week Large city (> 100,000)                   Charleroi
#> 455         6-7 days a week Large city (> 100,000)                    Maldegem
#> 456         6-7 days a week    Town (5,000-50,000)                   Rochefort
#> 457         6-7 days a week Large city (> 100,000)                     Seneffe
#> 458         6-7 days a week    Town (5,000-50,000)                      Pittem
#> 459         6-7 days a week      Village (< 5,000)         Watermaal-Bosvoorde
#> 460         6-7 days a week  City (50,000-100,000)                   Antwerpen
#> 461         6-7 days a week    Town (5,000-50,000)                  Zuienkerke
#> 462  Less than 1 day a week    Town (5,000-50,000)                   Zandhoven
#> 463         3-5 days a week Large city (> 100,000)                       Lille
#> 464         6-7 days a week Large city (> 100,000)                    Stabroek
#> 465         6-7 days a week    Town (5,000-50,000)                    Kruibeke
#> 466  Less than 1 day a week Large city (> 100,000)              Geraardsbergen
#> 467         6-7 days a week    Town (5,000-50,000)                      Manage
#> 468         1-2 days a week    Town (5,000-50,000)         Hamme (Dendermonde)
#> 469         3-5 days a week  City (50,000-100,000)                  Diepenbeek
#> 470  Less than 1 day a week Large city (> 100,000)                     Maaseik
#> 471         6-7 days a week Large city (> 100,000)                      Nijvel
#> 472         6-7 days a week    Town (5,000-50,000)                   Zandhoven
#> 473         6-7 days a week      Village (< 5,000)                     Stekene
#> 474         6-7 days a week    Town (5,000-50,000)                    Turnhout
#> 475         1-2 days a week  City (50,000-100,000)                   Kortemark
#> 476         6-7 days a week    Town (5,000-50,000)                     Marchin
#> 477         1-2 days a week  City (50,000-100,000)                      Ravels
#> 478         6-7 days a week    Town (5,000-50,000)         Sint-Jans-Molenbeek
#> 479  Less than 1 day a week    Town (5,000-50,000)                Knokke-Heist
#> 480         6-7 days a week  City (50,000-100,000)                 Tielt-Winge
#> 481         3-5 days a week Large city (> 100,000)                        Lier
#> 482         1-2 days a week Large city (> 100,000)                    Kortrijk
#> 483         6-7 days a week Large city (> 100,000)           Fontaine-l'Eveque
#> 484         6-7 days a week Large city (> 100,000)                     Evergem
#> 485         6-7 days a week Large city (> 100,000)                  Sankt Vith
#> 486         6-7 days a week Large city (> 100,000)                   Vilvoorde
#> 487         6-7 days a week    Town (5,000-50,000)                        Gent
#> 488         6-7 days a week    Town (5,000-50,000)                     Ledegem
#> 489         3-5 days a week  City (50,000-100,000)                      Aarlen
#> 490  Less than 1 day a week      Village (< 5,000)                         Aat
#> 491         6-7 days a week    Town (5,000-50,000)                       Libin
#> 492  Less than 1 day a week Large city (> 100,000)                    Kortrijk
#> 493  Less than 1 day a week Large city (> 100,000)                     Seneffe
#> 494         6-7 days a week  City (50,000-100,000)                      Nijvel
#> 495         6-7 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 496         6-7 days a week Large city (> 100,000)                       Libin
#> 497         6-7 days a week  City (50,000-100,000)                Blankenberge
#> 498         3-5 days a week    Town (5,000-50,000)                   Quaregnon
#> 499         6-7 days a week    Town (5,000-50,000)                      Perwez
#> 500         3-5 days a week      Village (< 5,000)                     Andenne
#> 501         6-7 days a week    Town (5,000-50,000)               Chaudfontaine
#> 502         6-7 days a week    Town (5,000-50,000)                   Lochristi
#> 503         6-7 days a week    Town (5,000-50,000)            Villers-la-Ville
#> 504         6-7 days a week Large city (> 100,000)                     Schoten
#> 505         1-2 days a week Large city (> 100,000)                       Thuin
#> 506         6-7 days a week    Town (5,000-50,000)                       Ciney
#> 507         6-7 days a week Large city (> 100,000)                       Menen
#> 508         6-7 days a week Large city (> 100,000)                     Hensies
#> 509         3-5 days a week  City (50,000-100,000)                     Malmedy
#> 510         6-7 days a week    Town (5,000-50,000)                   Frameries
#> 511         6-7 days a week    Town (5,000-50,000)                      Boussu
#> 512         6-7 days a week  City (50,000-100,000)                   Charleroi
#> 513         6-7 days a week Large city (> 100,000)                 Rijkevorsel
#> 514         6-7 days a week Large city (> 100,000)         Sint-Lievens-Houtem
#> 515         6-7 days a week Large city (> 100,000)                Saint-Hubert
#> 516         6-7 days a week  City (50,000-100,000)                      Brecht
#> 517         1-2 days a week      Village (< 5,000)                      Bilzen
#> 518         6-7 days a week      Village (< 5,000)                       Lille
#> 519         6-7 days a week    Town (5,000-50,000)                   Antwerpen
#> 520         6-7 days a week    Town (5,000-50,000)                    Beaumont
#> 521         6-7 days a week Large city (> 100,000)                       Menen
#> 522         3-5 days a week  City (50,000-100,000) Sint-Niklaas (Sint-Niklaas)
#> 523         6-7 days a week    Town (5,000-50,000)                       Itter
#> 524  Less than 1 day a week  City (50,000-100,000)                        Luik
#> 525         6-7 days a week    Town (5,000-50,000)                   Merelbeke
#> 526         6-7 days a week Large city (> 100,000)                     Anzegem
#> 527         6-7 days a week    Town (5,000-50,000)                       Ciney
#> 528         6-7 days a week  City (50,000-100,000)                        Luik
#> 529         6-7 days a week    Town (5,000-50,000)                       Libin
#> 530         6-7 days a week Large city (> 100,000)                    Kortrijk
#> 531         1-2 days a week Large city (> 100,000)                  Tenneville
#> 532         6-7 days a week    Town (5,000-50,000)                 Tessenderlo
#> 533         6-7 days a week Large city (> 100,000)                     Schoten
#> 534         6-7 days a week Large city (> 100,000)                       Silly
#> 535         6-7 days a week  City (50,000-100,000)                      Tubeke
#> 536         3-5 days a week Large city (> 100,000)                     Weismes
#> 537         6-7 days a week Large city (> 100,000)                      Manage
#> 538         6-7 days a week Large city (> 100,000)                        Geel
#> 539         6-7 days a week  City (50,000-100,000)                    Overijse
#> 540         6-7 days a week Large city (> 100,000)                      Brugge
#> 541         1-2 days a week  City (50,000-100,000)                   Merksplas
#> 542         6-7 days a week  City (50,000-100,000)                  Brasschaat
#> 543         6-7 days a week  City (50,000-100,000)                  Galmaarden
#> 544         6-7 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 545         3-5 days a week    Town (5,000-50,000)                   Koekelare
#> 546         3-5 days a week Large city (> 100,000)                      Bievre
#> 547         6-7 days a week    Town (5,000-50,000)     Halle (Halle-Vilvoorde)
#> 548         6-7 days a week      Village (< 5,000)                     Weismes
#> 549         6-7 days a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 550         6-7 days a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 551  Less than 1 day a week    Town (5,000-50,000)              Dilsen-Stokkem
#> 552         6-7 days a week Large city (> 100,000)                      Leuven
#> 553         1-2 days a week    Town (5,000-50,000)                       Balen
#> 554         6-7 days a week  City (50,000-100,000)                      Couvin
#> 555  Less than 1 day a week    Town (5,000-50,000)                    Vielsalm
#> 556         6-7 days a week Large city (> 100,000)                     Doornik
#> 557  Less than 1 day a week Large city (> 100,000)                         Aat
#> 558         6-7 days a week Large city (> 100,000)                   Anthisnes
#> 559         6-7 days a week Large city (> 100,000)                    Helecine
#> 560         3-5 days a week Large city (> 100,000)                   Antwerpen
#> 561         3-5 days a week  City (50,000-100,000)                        Luik
#> 562         3-5 days a week    Town (5,000-50,000)                       Eupen
#> 563         6-7 days a week    Town (5,000-50,000)                      Lijsem
#> 564         1-2 days a week    Town (5,000-50,000)                     Kontich
#> 565  Less than 1 day a week      Village (< 5,000)                    Aywaille
#> 566         6-7 days a week  City (50,000-100,000)                  Plombieres
#> 567         6-7 days a week Large city (> 100,000)                      Deinze
#> 568         1-2 days a week Large city (> 100,000)                   Ruiselede
#> 569  Less than 1 day a week  City (50,000-100,000)                      Deinze
#> 570         1-2 days a week    Town (5,000-50,000)                     Lanaken
#> 571         6-7 days a week    Town (5,000-50,000)                       Ronse
#> 572         6-7 days a week      Village (< 5,000)                 Hoogstraten
#> 573         6-7 days a week Large city (> 100,000)                        Gent
#> 574         6-7 days a week Large city (> 100,000)                   Harelbeke
#> 575         1-2 days a week    Town (5,000-50,000)                   Brunehaut
#> 576         6-7 days a week      Village (< 5,000)                      Lierde
#> 577         6-7 days a week Large city (> 100,000)                  Morlanwelz
#> 578  Less than 1 day a week    Town (5,000-50,000)                       Ukkel
#> 579         3-5 days a week    Town (5,000-50,000)                    Zedelgem
#> 580         6-7 days a week Large city (> 100,000)                      Staden
#> 581         6-7 days a week Large city (> 100,000)                     Kruisem
#> 582         6-7 days a week  City (50,000-100,000)                       Damme
#> 583         6-7 days a week Large city (> 100,000)                     Doornik
#> 584         1-2 days a week    Town (5,000-50,000)                    Affligem
#> 585         3-5 days a week Large city (> 100,000)               Philippeville
#> 586  Less than 1 day a week    Town (5,000-50,000)  Ottignies-Louvain-la-Neuve
#> 587  Less than 1 day a week Large city (> 100,000)                    Roosdaal
#> 588         6-7 days a week Large city (> 100,000)                       Trooz
#> 589  Less than 1 day a week Large city (> 100,000)                   Viroinval
#> 590         6-7 days a week    Town (5,000-50,000)                     Chastre
#> 591         6-7 days a week Large city (> 100,000)      Beveren (Sint-Niklaas)
#> 592         6-7 days a week    Town (5,000-50,000)                      Leuven
#> 593         6-7 days a week Large city (> 100,000)          Libramont-Chevigny
#> 594         6-7 days a week    Town (5,000-50,000)                    Oostende
#> 595         1-2 days a week Large city (> 100,000)                        Gent
#> 596         6-7 days a week    Town (5,000-50,000)                      Lommel
#> 597         1-2 days a week    Town (5,000-50,000)                    Hulshout
#> 598  Less than 1 day a week Large city (> 100,000)             's Gravenbrakel
#> 599         6-7 days a week Large city (> 100,000)         Frasnes-lez-Anvaing
#> 600         6-7 days a week      Village (< 5,000)                       Evere
#> 601         1-2 days a week    Town (5,000-50,000)                      Beerse
#> 602         3-5 days a week Large city (> 100,000)                    Hooglede
#> 603         6-7 days a week    Town (5,000-50,000)                     Doornik
#> 604                   Never Large city (> 100,000)                     Berlare
#> 605         3-5 days a week Large city (> 100,000)                      Ninove
#> 606         6-7 days a week  City (50,000-100,000)                   Zutendaal
#> 607         3-5 days a week Large city (> 100,000)                    Oostende
#> 608         3-5 days a week  City (50,000-100,000)                   Merelbeke
#> 609         3-5 days a week    Town (5,000-50,000)                    Assenede
#> 610         6-7 days a week Large city (> 100,000)                     Beersel
#> 611         6-7 days a week Large city (> 100,000)                       Balen
#> 612         1-2 days a week Large city (> 100,000)                       Namen
#> 613         1-2 days a week Large city (> 100,000)         Sint-Pieters-Woluwe
#> 614                   Never Large city (> 100,000)                      Manhay
#> 615         1-2 days a week    Town (5,000-50,000)                      Lessen
#> 616         6-7 days a week  City (50,000-100,000)                       Lille
#> 617         6-7 days a week    Town (5,000-50,000)                     Seneffe
#> 618         1-2 days a week Large city (> 100,000)                     Assesse
#> 619         1-2 days a week    Town (5,000-50,000)                      Couvin
#> 620         6-7 days a week  City (50,000-100,000)                   Charleroi
#> 621         6-7 days a week  City (50,000-100,000)               Sint-Laureins
#> 622         6-7 days a week    Town (5,000-50,000)                 Hoogstraten
#> 623         6-7 days a week Large city (> 100,000)                    Nassogne
#> 624         1-2 days a week Large city (> 100,000)                      Lessen
#> 625         3-5 days a week  City (50,000-100,000)               Aalst (Aalst)
#> 626  Less than 1 day a week Large city (> 100,000)                  Oudenaarde
#> 627         1-2 days a week  City (50,000-100,000)                    De Pinte
#> 628         1-2 days a week    Town (5,000-50,000)         Villers-Le-Bouillet
#> 629         6-7 days a week Large city (> 100,000)                       Wezet
#> 630         6-7 days a week      Village (< 5,000)                    Gembloux
#> 631         6-7 days a week  City (50,000-100,000)                      Wervik
#> 632         6-7 days a week    Town (5,000-50,000)                      Wervik
#> 633         6-7 days a week    Town (5,000-50,000) Sint-Niklaas (Sint-Niklaas)
#> 634  Less than 1 day a week  City (50,000-100,000)      Beveren (Sint-Niklaas)
#> 635         6-7 days a week    Town (5,000-50,000)                    Merchtem
#> 636         6-7 days a week  City (50,000-100,000)                      Esneux
#> 637         6-7 days a week    Town (5,000-50,000)                   Wasseiges
#> 638         6-7 days a week  City (50,000-100,000)                       Silly
#> 639         6-7 days a week Large city (> 100,000)                    Bouillon
#> 640  Less than 1 day a week    Town (5,000-50,000)                       Meise
#> 641         6-7 days a week Large city (> 100,000)                   Koekelare
#> 642         6-7 days a week Large city (> 100,000)                    Kortrijk
#> 643         1-2 days a week Large city (> 100,000)               Sint-Laureins
#> 644         6-7 days a week  City (50,000-100,000)                     Lanaken
#> 645         6-7 days a week Large city (> 100,000)                   Charleroi
#> 646         1-2 days a week  City (50,000-100,000)                      Ravels
#> 647         3-5 days a week Large city (> 100,000)                    Burdinne
#> 648         6-7 days a week    Town (5,000-50,000)                Blankenberge
#> 649  Less than 1 day a week  City (50,000-100,000)                 Denderleeuw
#> 650         6-7 days a week    Town (5,000-50,000)                    Floreffe
#> 651         3-5 days a week Large city (> 100,000)                     Jurbise
#> 652         3-5 days a week    Town (5,000-50,000)                  Oudsbergen
#> 653                   Never Large city (> 100,000)                    Peruwelz
#> 654         1-2 days a week    Town (5,000-50,000)                   Rotselaar
#> 655         6-7 days a week    Town (5,000-50,000)                      Ninove
#> 656         1-2 days a week Large city (> 100,000)                      Elzele
#> 657         1-2 days a week    Town (5,000-50,000)                     Doornik
#> 658         1-2 days a week  City (50,000-100,000)                   Antwerpen
#> 659         6-7 days a week  City (50,000-100,000)                      Deinze
#> 660         6-7 days a week  City (50,000-100,000)                    Deerlijk
#> 661         1-2 days a week  City (50,000-100,000)                       Silly
#> 662         3-5 days a week Large city (> 100,000)                 Eigenbrakel
#> 663         6-7 days a week Large city (> 100,000)                   Vilvoorde
#> 664         6-7 days a week    Town (5,000-50,000)                    Kaprijke
#> 665         1-2 days a week      Village (< 5,000)                      Wemmel
#> 666         6-7 days a week    Town (5,000-50,000)                   Frameries
#> 667         6-7 days a week Large city (> 100,000)           Merbes-le-Chateau
#> 668         6-7 days a week Large city (> 100,000)                     Hasselt
#> 669         6-7 days a week    Town (5,000-50,000)                 Rijkevorsel
#> 670         6-7 days a week    Town (5,000-50,000)                   Lochristi
#> 671         6-7 days a week  City (50,000-100,000)                    Oudergem
#> 672         1-2 days a week Large city (> 100,000)                   Herentals
#> 673         1-2 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 674         6-7 days a week  City (50,000-100,000)                    Zedelgem
#> 675         6-7 days a week    Town (5,000-50,000)                       Lille
#> 676         6-7 days a week Large city (> 100,000)                      Aalter
#> 677         6-7 days a week Large city (> 100,000)                   Zonnebeke
#> 678         6-7 days a week Large city (> 100,000)                     Hasselt
#> 679         1-2 days a week Large city (> 100,000)                    Beringen
#> 680         6-7 days a week    Town (5,000-50,000)                         Mol
#> 681         6-7 days a week      Village (< 5,000)                         Aat
#> 682         3-5 days a week    Town (5,000-50,000)                   Kortemark
#> 683         6-7 days a week Large city (> 100,000)                  Kortenaken
#> 684         6-7 days a week Large city (> 100,000)                    Walcourt
#> 685         3-5 days a week    Town (5,000-50,000)                        Bree
#> 686         6-7 days a week    Town (5,000-50,000)                   Poperinge
#> 687         6-7 days a week Large city (> 100,000)                      Aalter
#> 688         6-7 days a week  City (50,000-100,000)        Kapellen (Antwerpen)
#> 689         6-7 days a week Large city (> 100,000)                      Mettet
#> 690         6-7 days a week  City (50,000-100,000)                      Beerse
#> 691         6-7 days a week      Village (< 5,000)                     Herstal
#> 692         3-5 days a week  City (50,000-100,000)                    Overijse
#> 693  Less than 1 day a week    Town (5,000-50,000)                         Mol
#> 694  Less than 1 day a week Large city (> 100,000)                   Charleroi
#> 695         3-5 days a week Large city (> 100,000)                   Herentals
#> 696         6-7 days a week Large city (> 100,000)             Fosses-la-Ville
#> 697  Less than 1 day a week  City (50,000-100,000)                      Bilzen
#> 698         6-7 days a week Large city (> 100,000)                        Luik
#> 699         6-7 days a week Large city (> 100,000)                  Diepenbeek
#> 700         6-7 days a week Large city (> 100,000)           Fontaine-l'Eveque
#> 701         1-2 days a week    Town (5,000-50,000)                       Thuin
#> 702         6-7 days a week    Town (5,000-50,000)                     Zelzate
#> 703         6-7 days a week Large city (> 100,000)                        Gent
#> 704         6-7 days a week Large city (> 100,000)                    Estinnes
#> 705         1-2 days a week Large city (> 100,000)                      Bergen
#> 706  Less than 1 day a week Large city (> 100,000)                     Herselt
#> 707         3-5 days a week  City (50,000-100,000)                       Awans
#> 708         3-5 days a week    Town (5,000-50,000)                 Eigenbrakel
#> 709  Less than 1 day a week Large city (> 100,000)                        Lier
#> 710         6-7 days a week    Town (5,000-50,000)                      Veurne
#> 711         6-7 days a week  City (50,000-100,000)      Beveren (Sint-Niklaas)
#> 712         1-2 days a week Large city (> 100,000)                   Houthulst
#> 713         6-7 days a week  City (50,000-100,000)                 Ecaussinnes
#> 714         6-7 days a week    Town (5,000-50,000)                    Borgloon
#> 715         6-7 days a week      Village (< 5,000)                 Grobbendonk
#> 716         6-7 days a week    Town (5,000-50,000)                    Mechelen
#> 717         3-5 days a week    Town (5,000-50,000)                  Schaarbeek
#> 718  Less than 1 day a week  City (50,000-100,000)      Sint-Lambrechts-Woluwe
#> 719         6-7 days a week Large city (> 100,000)                    Lierneux
#> 720         3-5 days a week      Village (< 5,000)                   Antwerpen
#> 721         6-7 days a week Large city (> 100,000)                       Melle
#> 722         3-5 days a week    Town (5,000-50,000)                Knokke-Heist
#> 723  Less than 1 day a week  City (50,000-100,000)                       Quevy
#> 724         6-7 days a week Large city (> 100,000)                  Wachtebeke
#> 725         6-7 days a week Large city (> 100,000)                        Asse
#> 726         6-7 days a week Large city (> 100,000)                      Deinze
#> 727         1-2 days a week    Town (5,000-50,000)                       Gouvy
#> 728         6-7 days a week Large city (> 100,000)              Saint-Ghislain
#> 729         6-7 days a week    Town (5,000-50,000)          Jemeppe-sur-Sambre
#> 730         6-7 days a week Large city (> 100,000)                        Luik
#> 731         6-7 days a week Large city (> 100,000)                       Lasne
#> 732         6-7 days a week Large city (> 100,000)                     Andenne
#> 733         6-7 days a week Large city (> 100,000)                    Gingelom
#> 734         6-7 days a week    Town (5,000-50,000)                      Pittem
#> 735         3-5 days a week      Village (< 5,000)                      Binche
#> 736         1-2 days a week    Town (5,000-50,000)                      Boussu
#> 737         6-7 days a week  City (50,000-100,000)                  Butgenbach
#> 738         1-2 days a week Large city (> 100,000)                  Fauvillers
#> 739         6-7 days a week    Town (5,000-50,000)                   Dentergem
#> 740         3-5 days a week Large city (> 100,000)                 Sint-Gillis
#> 741         6-7 days a week Large city (> 100,000)                    Vielsalm
#> 742                   Never    Town (5,000-50,000)                        Pelt
#> 743         6-7 days a week    Town (5,000-50,000)                   Charleroi
#> 744         6-7 days a week Large city (> 100,000)                       Trooz
#> 745         1-2 days a week  City (50,000-100,000)                     Evergem
#> 746         6-7 days a week  City (50,000-100,000)                     Evergem
#> 747         6-7 days a week    Town (5,000-50,000)                  Bekkevoort
#> 748         6-7 days a week  City (50,000-100,000)                   Antwerpen
#> 749         6-7 days a week    Town (5,000-50,000)                      Gesves
#> 750         6-7 days a week    Town (5,000-50,000)                     Assesse
#> 751         3-5 days a week Large city (> 100,000)                     Andenne
#> 752         6-7 days a week    Town (5,000-50,000)                     Jabbeke
#> 753         6-7 days a week Large city (> 100,000)                     Hasselt
#> 754         6-7 days a week      Village (< 5,000)           Fontaine-l'Eveque
#> 755         6-7 days a week    Town (5,000-50,000)                     Seneffe
#> 756         6-7 days a week Large city (> 100,000)                      Bergen
#> 757         6-7 days a week Large city (> 100,000)                      Zinnik
#> 758         1-2 days a week Large city (> 100,000)                 Hoogstraten
#> 759         1-2 days a week    Town (5,000-50,000)                   Antwerpen
#> 760         6-7 days a week    Town (5,000-50,000)                    Verviers
#> 761         6-7 days a week  City (50,000-100,000)                       Lille
#> 762         6-7 days a week    Town (5,000-50,000)                        Genk
#> 763         6-7 days a week  City (50,000-100,000)                      Ninove
#> 764         6-7 days a week Large city (> 100,000)         Hamme (Dendermonde)
#> 765         6-7 days a week Large city (> 100,000)                  Kortenaken
#> 766         1-2 days a week Large city (> 100,000)                    Hemiksem
#> 767         3-5 days a week    Town (5,000-50,000)                  Kortenberg
#> 768         6-7 days a week  City (50,000-100,000)                  Wachtebeke
#> 769         3-5 days a week Large city (> 100,000)                     Ledegem
#> 770         6-7 days a week    Town (5,000-50,000)                      Mettet
#> 771         6-7 days a week  City (50,000-100,000)                   Wasseiges
#> 772         6-7 days a week  City (50,000-100,000)                       Namen
#> 773  Less than 1 day a week Large city (> 100,000)                 Tessenderlo
#> 774         6-7 days a week Large city (> 100,000)                        Hoei
#> 775         6-7 days a week    Town (5,000-50,000)                    Wevelgem
#> 776         6-7 days a week Large city (> 100,000)                      Laarne
#> 777         3-5 days a week  City (50,000-100,000)                     Kinrooi
#> 778         6-7 days a week    Town (5,000-50,000)                     Dilbeek
#> 779         6-7 days a week Large city (> 100,000)                       Zemst
#> 780         1-2 days a week      Village (< 5,000)                    Gingelom
#> 781         6-7 days a week Large city (> 100,000)                       Namen
#> 782         6-7 days a week Large city (> 100,000)                       Heron
#> 783         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 784         6-7 days a week    Town (5,000-50,000)              Aiseau-Presles
#> 785         1-2 days a week  City (50,000-100,000)                    Borgloon
#> 786         6-7 days a week  City (50,000-100,000)                    Westerlo
#> 787         1-2 days a week Large city (> 100,000)                 Colfontaine
#> 788         1-2 days a week    Town (5,000-50,000)   Vorst (Brussel-Hoofdstad)
#> 789         1-2 days a week      Village (< 5,000)                    Beringen
#> 790         6-7 days a week  City (50,000-100,000)                   Havelange
#> 791  Less than 1 day a week Large city (> 100,000)   Neufchateau (Neufchateau)
#> 792         6-7 days a week Large city (> 100,000)                         Mol
#> 793         6-7 days a week Large city (> 100,000)                       Rumst
#> 794         1-2 days a week  City (50,000-100,000)           Puurs-Sint-Amands
#> 795         1-2 days a week Large city (> 100,000)                     Beernem
#> 796         6-7 days a week Large city (> 100,000)                     Walhain
#> 797  Less than 1 day a week  City (50,000-100,000)                    Kortrijk
#> 798         6-7 days a week      Village (< 5,000)                   Moorslede
#> 799         6-7 days a week Large city (> 100,000)                   Merelbeke
#> 800         6-7 days a week    Town (5,000-50,000)                      Wervik
#> 801         6-7 days a week Large city (> 100,000)          Mont-Saint-Guibert
#> 802         3-5 days a week Large city (> 100,000)                      Opwijk
#> 803  Less than 1 day a week  City (50,000-100,000)                      Opwijk
#> 804         6-7 days a week  City (50,000-100,000)                    Oostende
#> 805         6-7 days a week    Town (5,000-50,000)                    Wijnegem
#> 806         1-2 days a week Large city (> 100,000)                Burg-Reuland
#> 807         3-5 days a week Large city (> 100,000)                      Jalhay
#> 808         6-7 days a week Large city (> 100,000)                     Andenne
#> 809         6-7 days a week    Town (5,000-50,000)                       Wanze
#> 810  Less than 1 day a week  City (50,000-100,000)                  Huldenberg
#> 811         6-7 days a week Large city (> 100,000)                     Seraing
#> 812         6-7 days a week  City (50,000-100,000)                     Anzegem
#> 813         6-7 days a week Large city (> 100,000)                   Ruiselede
#> 814         1-2 days a week Large city (> 100,000)                        Ohey
#> 815         1-2 days a week Large city (> 100,000)                      Perwez
#> 816         6-7 days a week Large city (> 100,000)        Kapellen (Antwerpen)
#> 817         1-2 days a week    Town (5,000-50,000)                   Erpe-Mere
#> 818         6-7 days a week  City (50,000-100,000)                       Ieper
#> 819         1-2 days a week  City (50,000-100,000)                      Berloz
#> 820         6-7 days a week    Town (5,000-50,000)                  Oosterzele
#> 821         1-2 days a week    Town (5,000-50,000)                     Jabbeke
#> 822  Less than 1 day a week Large city (> 100,000)              Grace-Hollogne
#> 823         1-2 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 824         6-7 days a week  City (50,000-100,000)                  Sankt Vith
#> 825         3-5 days a week  City (50,000-100,000)                      Deinze
#> 826         6-7 days a week Large city (> 100,000)                      Bergen
#> 827         6-7 days a week Large city (> 100,000)                 Kluisbergen
#> 828         6-7 days a week    Town (5,000-50,000)                      Brugge
#> 829         6-7 days a week Large city (> 100,000)                       Zemst
#> 830         6-7 days a week  City (50,000-100,000)                     Genappe
#> 831         6-7 days a week  City (50,000-100,000)                      Elsene
#> 832         6-7 days a week  City (50,000-100,000)                    Peruwelz
#> 833         6-7 days a week  City (50,000-100,000)                       Silly
#> 834         1-2 days a week    Town (5,000-50,000)              Saint-Ghislain
#> 835         6-7 days a week  City (50,000-100,000)                 Erquelinnes
#> 836         6-7 days a week    Town (5,000-50,000)                     Beernem
#> 837  Less than 1 day a week Large city (> 100,000)                      Lummen
#> 838  Less than 1 day a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 839         6-7 days a week      Village (< 5,000)                     Mortsel
#> 840         6-7 days a week Large city (> 100,000)                      Beerse
#> 841         6-7 days a week  City (50,000-100,000)                      Voeren
#> 842         6-7 days a week  City (50,000-100,000)                    Merchtem
#> 843         6-7 days a week Large city (> 100,000)                     Maaseik
#> 844  Less than 1 day a week    Town (5,000-50,000)                      Bergen
#> 845         6-7 days a week Large city (> 100,000)                        Asse
#> 846         1-2 days a week Large city (> 100,000)                  Grimbergen
#> 847         6-7 days a week    Town (5,000-50,000)               Vaux-sur-Sure
#> 848         6-7 days a week    Town (5,000-50,000)                       Jette
#> 849         3-5 days a week Large city (> 100,000)                      Gistel
#> 850         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 851         6-7 days a week Large city (> 100,000)                   Bonheiden
#> 852                   Never Large city (> 100,000)                Lichtervelde
#> 853         3-5 days a week Large city (> 100,000)                      Couvin
#> 854         6-7 days a week Large city (> 100,000)                      Dinant
#> 855         1-2 days a week    Town (5,000-50,000)                   Gerpinnes
#> 856         6-7 days a week Large city (> 100,000)                 Waasmunster
#> 857         1-2 days a week  City (50,000-100,000)                Saint-Hubert
#> 858         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 859         6-7 days a week Large city (> 100,000)                 Colfontaine
#> 860         3-5 days a week Large city (> 100,000)                    Bouillon
#> 861                   Never    Town (5,000-50,000)              Geraardsbergen
#> 862         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 863         3-5 days a week Large city (> 100,000)                  Galmaarden
#> 864         6-7 days a week    Town (5,000-50,000)                      Duffel
#> 865         6-7 days a week Large city (> 100,000)                     Hannuit
#> 866         6-7 days a week      Village (< 5,000)                   Charleroi
#> 867  Less than 1 day a week    Town (5,000-50,000)                      Kuurne
#> 868         3-5 days a week  City (50,000-100,000)                   Ganshoren
#> 869         6-7 days a week    Town (5,000-50,000)                    Hooglede
#> 870         3-5 days a week    Town (5,000-50,000)                      Beerse
#> 871         3-5 days a week Large city (> 100,000)                     Hoeselt
#> 872         6-7 days a week Large city (> 100,000)                    Haaltert
#> 873         6-7 days a week Large city (> 100,000)                     Walhain
#> 874         3-5 days a week Large city (> 100,000)                    Zottegem
#> 875         1-2 days a week  City (50,000-100,000)                Saint-Hubert
#> 876         6-7 days a week    Town (5,000-50,000)                     Walhain
#> 877         1-2 days a week    Town (5,000-50,000)                   Antwerpen
#> 878         6-7 days a week    Town (5,000-50,000)                    Zottegem
#> 879         3-5 days a week      Village (< 5,000)   Neufchateau (Neufchateau)
#> 880         3-5 days a week  City (50,000-100,000)                      Lessen
#> 881         6-7 days a week  City (50,000-100,000)                     Waregem
#> 882         1-2 days a week    Town (5,000-50,000)          Libramont-Chevigny
#> 883         3-5 days a week Large city (> 100,000)                     Edingen
#> 884         3-5 days a week      Village (< 5,000)                   Rixensart
#> 885         6-7 days a week    Town (5,000-50,000)                         Aat
#> 886         6-7 days a week Large city (> 100,000)        Saint-Leger (Virton)
#> 887         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 888         6-7 days a week    Town (5,000-50,000)                       Rumst
#> 889         1-2 days a week Large city (> 100,000)                    Wevelgem
#> 890         3-5 days a week  City (50,000-100,000)                       Balen
#> 891         6-7 days a week Large city (> 100,000)                     Fleurus
#> 892         1-2 days a week Large city (> 100,000)                     Lontzen
#> 893         6-7 days a week  City (50,000-100,000)                       Yvoir
#> 894         6-7 days a week      Village (< 5,000)                Maasmechelen
#> 895         1-2 days a week    Town (5,000-50,000)                     Torhout
#> 896         6-7 days a week  City (50,000-100,000)                      Ravels
#> 897         6-7 days a week Large city (> 100,000)                       Ukkel
#> 898         6-7 days a week Large city (> 100,000)                     Lebbeke
#> 899         3-5 days a week Large city (> 100,000)                        Luik
#> 900         6-7 days a week      Village (< 5,000)                   Kalmthout
#> 901         1-2 days a week Large city (> 100,000)                      Celles
#> 902         1-2 days a week  City (50,000-100,000)                        Geel
#> 903         6-7 days a week  City (50,000-100,000)                      Lommel
#> 904         6-7 days a week Large city (> 100,000)                  Wuustwezel
#> 905         6-7 days a week    Town (5,000-50,000)                       Lille
#> 906         1-2 days a week    Town (5,000-50,000)                       Ieper
#> 907         1-2 days a week Large city (> 100,000)                      Wellin
#> 908         6-7 days a week    Town (5,000-50,000)                   Bullingen
#> 909         6-7 days a week    Town (5,000-50,000)         Frasnes-lez-Anvaing
#> 910         6-7 days a week    Town (5,000-50,000)                   Antwerpen
#> 911         6-7 days a week      Village (< 5,000)                     Brussel
#> 912         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 913         1-2 days a week  City (50,000-100,000)                      Virton
#> 914  Less than 1 day a week  City (50,000-100,000)                      Hotton
#> 915         6-7 days a week    Town (5,000-50,000)                    Soumagne
#> 916  Less than 1 day a week Large city (> 100,000)               Philippeville
#> 917         6-7 days a week    Town (5,000-50,000)                       Zemst
#> 918         6-7 days a week Large city (> 100,000)                        Geel
#> 919         6-7 days a week Large city (> 100,000)                      Brakel
#> 920         6-7 days a week Large city (> 100,000)                  Oosterzele
#> 921         6-7 days a week    Town (5,000-50,000)                    Sprimont
#> 922         6-7 days a week  City (50,000-100,000)                       Ukkel
#> 923         6-7 days a week Large city (> 100,000)                       Wezet
#> 924         6-7 days a week    Town (5,000-50,000)                   Houthulst
#> 925         6-7 days a week    Town (5,000-50,000)             's Gravenbrakel
#> 926                   Never    Town (5,000-50,000)                    Messancy
#> 927         6-7 days a week    Town (5,000-50,000)                    Koksijde
#> 928         6-7 days a week    Town (5,000-50,000)                  Morlanwelz
#> 929         6-7 days a week Large city (> 100,000)                   Antwerpen
#> 930         6-7 days a week Large city (> 100,000)                     Berlare
#> 931  Less than 1 day a week    Town (5,000-50,000)                   Kortemark
#> 932         1-2 days a week  City (50,000-100,000)                       Rumst
#> 933  Less than 1 day a week Large city (> 100,000)                      Lommel
#> 934         6-7 days a week Large city (> 100,000)                  Buggenhout
#> 935         6-7 days a week    Town (5,000-50,000)                    Hastiere
#> 936         3-5 days a week Large city (> 100,000)                   Herentals
#> 937         6-7 days a week Large city (> 100,000)                      Ninove
#> 938         6-7 days a week    Town (5,000-50,000)                Burg-Reuland
#> 939         3-5 days a week    Town (5,000-50,000)                  Lo-Reninge
#> 940         6-7 days a week Large city (> 100,000)                        Gent
#> 941         1-2 days a week Large city (> 100,000)          Libramont-Chevigny
#> 942         6-7 days a week Large city (> 100,000)                    Haaltert
#> 943  Less than 1 day a week Large city (> 100,000)              Grace-Hollogne
#> 944         6-7 days a week Large city (> 100,000)                     Waregem
#> 945         6-7 days a week      Village (< 5,000)                        Luik
#> 946  Less than 1 day a week    Town (5,000-50,000)                    Kortrijk
#> 947         6-7 days a week    Town (5,000-50,000)                       Balen
#> 948         6-7 days a week Large city (> 100,000)                       Waver
#> 949         6-7 days a week    Town (5,000-50,000)                       Zemst
#> 950         6-7 days a week    Town (5,000-50,000)                        Lier
#> 951         3-5 days a week Large city (> 100,000)                        Peer
#> 952         6-7 days a week    Town (5,000-50,000)                 Zwijndrecht
#> 953  Less than 1 day a week Large city (> 100,000)                  Fauvillers
#> 954         6-7 days a week Large city (> 100,000)                      Izegem
#> 955  Less than 1 day a week    Town (5,000-50,000)                    Borgloon
#> 956         6-7 days a week    Town (5,000-50,000)                    Beaumont
#> 957         6-7 days a week  City (50,000-100,000)                    Lievegem
#> 958         3-5 days a week Large city (> 100,000)                   Antwerpen
#> 959         6-7 days a week  City (50,000-100,000)                      Deinze
#> 960         6-7 days a week    Town (5,000-50,000)                     Aubange
#> 961         1-2 days a week Large city (> 100,000)                   Pepinster
#> 962         6-7 days a week Large city (> 100,000)                      Rebecq
#> 963         6-7 days a week    Town (5,000-50,000)                 Ecaussinnes
#> 964  Less than 1 day a week Large city (> 100,000)                     Schelle
#> 965         6-7 days a week Large city (> 100,000)                    Beaumont
#> 966         6-7 days a week Large city (> 100,000)                   Frameries
#> 967  Less than 1 day a week    Town (5,000-50,000)                   Kasterlee
#> 968         6-7 days a week    Town (5,000-50,000)                     Waregem
#> 969         1-2 days a week Large city (> 100,000)                       Engis
#> 970         6-7 days a week  City (50,000-100,000)                      Brugge
#> 971         6-7 days a week      Village (< 5,000)           Fontaine-l'Eveque
#> 972         1-2 days a week      Village (< 5,000)                   Antwerpen
#> 973         1-2 days a week      Village (< 5,000)                      Deinze
#> 974         6-7 days a week Large city (> 100,000)                      Veurne
#> 975         6-7 days a week Large city (> 100,000)              Geraardsbergen
#> 976         1-2 days a week  City (50,000-100,000)                     Herselt
#> 977         1-2 days a week Large city (> 100,000)                   Florennes
#> 978         6-7 days a week    Town (5,000-50,000)                     Brussel
#> 979         6-7 days a week Large city (> 100,000)                        Geel
#> 980         6-7 days a week Large city (> 100,000)                    Tongeren
#> 981         6-7 days a week  City (50,000-100,000)                     Hasselt
#> 982         6-7 days a week Large city (> 100,000)                       Thuin
#> 983         6-7 days a week    Town (5,000-50,000)                    Arendonk
#> 984         3-5 days a week  City (50,000-100,000)           Merbes-le-Chateau
#> 985         1-2 days a week Large city (> 100,000)                    Gembloux
#> 986         3-5 days a week Large city (> 100,000)                      Durbuy
#> 987                   Never    Town (5,000-50,000)                        Gent
#> 988  Less than 1 day a week    Town (5,000-50,000)                   Rixensart
#> 989         6-7 days a week    Town (5,000-50,000)                    Arendonk
#> 990         3-5 days a week      Village (< 5,000)                    Beringen
#> 991         6-7 days a week Large city (> 100,000)                 Sambreville
#> 992         6-7 days a week Large city (> 100,000)               Aalst (Aalst)
#> 993         3-5 days a week    Town (5,000-50,000)                    Lievegem
#> 994         1-2 days a week    Town (5,000-50,000)              Saint-Ghislain
#> 995         1-2 days a week    Town (5,000-50,000)                      Binche
#> 996         1-2 days a week Large city (> 100,000)                       Lasne
#> 997         6-7 days a week Large city (> 100,000)                       Retie
#> 998         3-5 days a week    Town (5,000-50,000)                     Fleurus
#> 999         6-7 days a week Large city (> 100,000)                      Tienen
#> 1000        6-7 days a week  City (50,000-100,000)                      Edegem
#> 1001        3-5 days a week    Town (5,000-50,000)                       Waver
#> 1002        6-7 days a week  City (50,000-100,000)            Sint-Gillis-Waas
#> 1003        1-2 days a week Large city (> 100,000)                   Roeselare
#> 1004 Less than 1 day a week  City (50,000-100,000)                      Mettet
#> 1005        6-7 days a week Large city (> 100,000)                  Bernissart
#> 1006        6-7 days a week Large city (> 100,000)                   Hoeilaart
#> 1007        6-7 days a week Large city (> 100,000)                         Aat
#> 1008        3-5 days a week    Town (5,000-50,000)                    De Panne
#> 1009        6-7 days a week Large city (> 100,000)                       Ukkel
#> 1010 Less than 1 day a week  City (50,000-100,000)                Oud-Turnhout
#> 1011        1-2 days a week Large city (> 100,000)                      Izegem
#> 1012        6-7 days a week    Town (5,000-50,000)                     Herzele
#> 1013        6-7 days a week    Town (5,000-50,000)                      Bergen
#> 1014        6-7 days a week    Town (5,000-50,000)                        Asse
#> 1015        6-7 days a week Large city (> 100,000)                   Antwerpen
#> 1016        1-2 days a week  City (50,000-100,000)                    Gingelom
#> 1017        6-7 days a week    Town (5,000-50,000)                      Veurne
#> 1018        6-7 days a week      Village (< 5,000)                     Bocholt
#> 1019        6-7 days a week    Town (5,000-50,000)     Halle (Halle-Vilvoorde)
#> 1020 Less than 1 day a week  City (50,000-100,000)                   Antwerpen
#> 1021        6-7 days a week Large city (> 100,000)                 Cerfontaine
#> 1022        6-7 days a week      Village (< 5,000)                    Gembloux
#> 1023        3-5 days a week Large city (> 100,000)                  Plombieres
#> 1024        6-7 days a week  City (50,000-100,000)                      Couvin
#> 1025 Less than 1 day a week Large city (> 100,000)                  Fernelmont
#> 1026        6-7 days a week Large city (> 100,000)               Aalst (Aalst)
#> 1027        6-7 days a week    Town (5,000-50,000)                       Temse
#> 1028        6-7 days a week Large city (> 100,000)                   Zandhoven
#> 1029 Less than 1 day a week Large city (> 100,000)                      Nijvel
#> 1030        6-7 days a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 1031        6-7 days a week Large city (> 100,000)                      Brugge
#> 1032        3-5 days a week Large city (> 100,000)                  Oosterzele
#> 1033        6-7 days a week    Town (5,000-50,000)                      Landen
#> 1034        6-7 days a week  City (50,000-100,000)                    Gembloux
#> 1035        3-5 days a week  City (50,000-100,000)                      Bertem
#> 1036        1-2 days a week Large city (> 100,000)                    Bierbeek
#> 1037        6-7 days a week    Town (5,000-50,000)                   Antwerpen
#> 1038        1-2 days a week Large city (> 100,000)                     Lanaken
#> 1039        6-7 days a week    Town (5,000-50,000)                Knokke-Heist
#> 1040        6-7 days a week Large city (> 100,000)              Saint-Ghislain
#> 1041        6-7 days a week Large city (> 100,000)            Sint-Gillis-Waas
#> 1042        6-7 days a week    Town (5,000-50,000)                       Malle
#> 1043 Less than 1 day a week    Town (5,000-50,000)                        Lier
#> 1044        6-7 days a week  City (50,000-100,000)  Ottignies-Louvain-la-Neuve
#> 1045        6-7 days a week    Town (5,000-50,000)           Puurs-Sint-Amands
#> 1046        6-7 days a week Large city (> 100,000)                      Fleron
#> 1047        6-7 days a week Large city (> 100,000)                    Kortrijk
#> 1048        6-7 days a week Large city (> 100,000)                   Antwerpen
#> 1049        6-7 days a week  City (50,000-100,000)                      Zinnik
#> 1050        6-7 days a week Large city (> 100,000)                     Leglise
#> 1051        6-7 days a week Large city (> 100,000)                      Elzele
#> 1052        6-7 days a week    Town (5,000-50,000)                      Ravels
#> 1053        6-7 days a week  City (50,000-100,000)                   Vloesberg
#> 1054        6-7 days a week Large city (> 100,000)                   Oudenburg
#> 1055        6-7 days a week    Town (5,000-50,000)              Grace-Hollogne
#> 1056        6-7 days a week Large city (> 100,000)                      Esneux
#> 1057        6-7 days a week  City (50,000-100,000)                    Assenede
#> 1058        6-7 days a week Large city (> 100,000)                    Mechelen
#> 1059        6-7 days a week  City (50,000-100,000)              Saint-Ghislain
#> 1060 Less than 1 day a week  City (50,000-100,000)           Heist-op-den-Berg
#> 1061        6-7 days a week Large city (> 100,000)                    Horebeke
#> 1062        6-7 days a week      Village (< 5,000)                        Genk
#> 1063        1-2 days a week Large city (> 100,000)          Sint-Genesius-Rode
#> 1064        6-7 days a week    Town (5,000-50,000)                      Bergen
#> 1065        6-7 days a week    Town (5,000-50,000)                Sint-Truiden
#> 1066        1-2 days a week Large city (> 100,000)                    Ichtegem
#> 1067        6-7 days a week    Town (5,000-50,000)                     Doornik
#> 1068        6-7 days a week    Town (5,000-50,000)             Wezembeek-Oppem
#> 1069        6-7 days a week  City (50,000-100,000)                  Daverdisse
#> 1070        6-7 days a week  City (50,000-100,000)                      Lommel
#> 1071                  Never Large city (> 100,000)                   Vloesberg
#> 1072        6-7 days a week    Town (5,000-50,000)                      Brakel
#> 1073 Less than 1 day a week    Town (5,000-50,000)   Neufchateau (Neufchateau)
#> 1074        6-7 days a week Large city (> 100,000)               Vaux-sur-Sure
#> 1075        6-7 days a week  City (50,000-100,000)                  Grimbergen
#> 1076        6-7 days a week Large city (> 100,000)                     Hensies
#> 1077        6-7 days a week  City (50,000-100,000)                    Westerlo
#> 1078        3-5 days a week    Town (5,000-50,000)                   Antwerpen
#> 1079        1-2 days a week  City (50,000-100,000)                     Berlare
#> 1080        6-7 days a week    Town (5,000-50,000)                      Couvin
#> 1081 Less than 1 day a week    Town (5,000-50,000)                  Courcelles
#> 1082        6-7 days a week    Town (5,000-50,000)                      Lessen
#> 1083        1-2 days a week Large city (> 100,000)                       Waver
#> 1084        3-5 days a week  City (50,000-100,000)         Montigny-le-Tilleul
#> 1085        6-7 days a week Large city (> 100,000)                    Sprimont
#> 1086        6-7 days a week    Town (5,000-50,000)                      Ternat
#> 1087        6-7 days a week Large city (> 100,000)                    Kortrijk
#> 1088 Less than 1 day a week    Town (5,000-50,000)                   Antwerpen
#> 1089        6-7 days a week    Town (5,000-50,000)                 Hoogstraten
#> 1090        6-7 days a week  City (50,000-100,000)                    Westerlo
#> 1091        1-2 days a week Large city (> 100,000)                      Wervik
#> 1092        6-7 days a week      Village (< 5,000)                      Haacht
#> 1093        6-7 days a week Large city (> 100,000)                 La Louviere
#> 1094        3-5 days a week Large city (> 100,000)                     Brussel
#> 1095        6-7 days a week Large city (> 100,000)                      Lommel
#> 1096        1-2 days a week Large city (> 100,000)                   Zandhoven
#> 1097        6-7 days a week  City (50,000-100,000)                Saint-Hubert
#> 1098        6-7 days a week    Town (5,000-50,000)                       Ranst
#> 1099 Less than 1 day a week    Town (5,000-50,000)                    Zonhoven
#> 1100        6-7 days a week Large city (> 100,000)                  Nieuwpoort
#> 1101        1-2 days a week    Town (5,000-50,000)                     Leglise
#> 1102 Less than 1 day a week    Town (5,000-50,000)                       Namen
#> 1103        1-2 days a week Large city (> 100,000)                    Kruibeke
#> 1104        6-7 days a week Large city (> 100,000)                    Zottegem
#> 1105        3-5 days a week      Village (< 5,000)                    Walcourt
#> 1106        6-7 days a week Large city (> 100,000)                      Herent
#> 1107 Less than 1 day a week    Town (5,000-50,000)                      Mettet
#> 1108        6-7 days a week      Village (< 5,000)                Burg-Reuland
#> 1109        6-7 days a week      Village (< 5,000)                     Gedinne
#> 1110        1-2 days a week      Village (< 5,000)                    Assenede
#> 1111        6-7 days a week  City (50,000-100,000)                   Antwerpen
#> 1112        6-7 days a week Large city (> 100,000)                       Damme
#> 1113        6-7 days a week Large city (> 100,000)                      Brugge
#> 1114 Less than 1 day a week Large city (> 100,000)                  Oudenaarde
#> 1115        6-7 days a week    Town (5,000-50,000)                   Charleroi
#> 1116 Less than 1 day a week Large city (> 100,000)                      Lommel
#> 1117        1-2 days a week Large city (> 100,000)                     Seraing
#> 1118        6-7 days a week Large city (> 100,000)                 Somme-Leuze
#> 1119        6-7 days a week Large city (> 100,000)                   Kalmthout
#> 1120        1-2 days a week    Town (5,000-50,000)     Chapelle-lez-Herlaimont
#> 1121        3-5 days a week Large city (> 100,000)                      Nijvel
#> 1122        6-7 days a week Large city (> 100,000)               Tielt (Tielt)
#> 1123                  Never  City (50,000-100,000)                     Bocholt
#> 1124 Less than 1 day a week    Town (5,000-50,000)                    Soumagne
#> 1125        1-2 days a week  City (50,000-100,000)                       Diest
#> 1126        3-5 days a week      Village (< 5,000)                   Charleroi
#> 1127        6-7 days a week    Town (5,000-50,000)                       Eupen
#> 1128        6-7 days a week  City (50,000-100,000)           Heist-op-den-Berg
#> 1129        1-2 days a week    Town (5,000-50,000)                   Charleroi
#> 1130        6-7 days a week Large city (> 100,000)                      Laarne
#> 1131        6-7 days a week  City (50,000-100,000)                      Brugge
#> 1132        6-7 days a week  City (50,000-100,000)                      Aalter
#> 1133        3-5 days a week    Town (5,000-50,000)                      Ravels
#> 1134        1-2 days a week  City (50,000-100,000)              Aiseau-Presles
#> 1135        6-7 days a week Large city (> 100,000)                  Oosterzele
#> 1136        1-2 days a week Large city (> 100,000)                    Gembloux
#> 1137 Less than 1 day a week  City (50,000-100,000)                    Affligem
#> 1138 Less than 1 day a week  City (50,000-100,000)              Aiseau-Presles
#> 1139        6-7 days a week Large city (> 100,000)                   Zonnebeke
#> 1140        6-7 days a week Large city (> 100,000)                 Dendermonde
#> 1141                  Never Large city (> 100,000)                      Mettet
#> 1142        6-7 days a week Large city (> 100,000)                 Zwijndrecht
#> 1143        1-2 days a week Large city (> 100,000)             Wezembeek-Oppem
#> 1144        1-2 days a week Large city (> 100,000)                Burg-Reuland
#> 1145        1-2 days a week  City (50,000-100,000)                    Zonhoven
#> 1146        6-7 days a week Large city (> 100,000)                    Tervuren
#> 1147        3-5 days a week    Town (5,000-50,000)                       Zwalm
#> 1148        3-5 days a week  City (50,000-100,000)                       Herve
#> 1149        6-7 days a week    Town (5,000-50,000)          Jemeppe-sur-Sambre
#> 1150 Less than 1 day a week  City (50,000-100,000)                       Jette
#> 1151        6-7 days a week Large city (> 100,000)                     Genappe
#> 1152        6-7 days a week  City (50,000-100,000)                       Ieper
#> 1153        6-7 days a week Large city (> 100,000)                    Tongeren
#> 1154        6-7 days a week Large city (> 100,000)                       Gouvy
#> 1155        6-7 days a week    Town (5,000-50,000)            Chaumont-Gistoux
#> 1156        1-2 days a week  City (50,000-100,000)                        Asse
#> 1157 Less than 1 day a week      Village (< 5,000)                   Charleroi
#> 1158        6-7 days a week    Town (5,000-50,000)                Saint-Hubert
#> 1159        6-7 days a week    Town (5,000-50,000)                      Dinant
#> 1160        6-7 days a week    Town (5,000-50,000)  Ottignies-Louvain-la-Neuve
#> 1161 Less than 1 day a week    Town (5,000-50,000)                   Sombreffe
#> 1162        6-7 days a week Large city (> 100,000)                       Meise
#> 1163        6-7 days a week Large city (> 100,000)         Sint-Lievens-Houtem
#> 1164        6-7 days a week Large city (> 100,000)                     Dilbeek
#> 1165        6-7 days a week Large city (> 100,000)                      Kuurne
#> 1166        6-7 days a week Large city (> 100,000)                 Dendermonde
#> 1167        1-2 days a week    Town (5,000-50,000)                     Hensies
#> 1168        3-5 days a week  City (50,000-100,000)                       Balen
#> 1169        1-2 days a week  City (50,000-100,000)                Knokke-Heist
#> 1170        6-7 days a week    Town (5,000-50,000)          Libramont-Chevigny
#> 1171        3-5 days a week    Town (5,000-50,000)                    Aarschot
#> 1172        1-2 days a week Large city (> 100,000)                 La Louviere
#> 1173 Less than 1 day a week    Town (5,000-50,000)                   Ferrieres
#> 1174 Less than 1 day a week Large city (> 100,000)                 Florenville
#> 1175        6-7 days a week  City (50,000-100,000)                  Courcelles
#> 1176        6-7 days a week  City (50,000-100,000)                   Gerpinnes
#> 1177        1-2 days a week    Town (5,000-50,000)                  Estaimpuis
#> 1178 Less than 1 day a week Large city (> 100,000)                   Lochristi
#> 1179        6-7 days a week Large city (> 100,000)                    Oostende
#> 1180        6-7 days a week Large city (> 100,000)                      Brugge
#> 1181        6-7 days a week    Town (5,000-50,000)                  Schaarbeek
#> 1182        1-2 days a week    Town (5,000-50,000)                    Maldegem
#> 1183        6-7 days a week    Town (5,000-50,000)                    Zedelgem
#> 1184        6-7 days a week Large city (> 100,000)                      Chimay
#> 1185        6-7 days a week  City (50,000-100,000)                Sint-Truiden
#> 1186        6-7 days a week    Town (5,000-50,000)            Hove (Antwerpen)
#> 1187        6-7 days a week  City (50,000-100,000) Sint-Niklaas (Sint-Niklaas)
#> 1188        6-7 days a week Large city (> 100,000)                        Lens
#> 1189        1-2 days a week Large city (> 100,000)                   Maarkedal
#> 1190        1-2 days a week Large city (> 100,000)                       Namen
#> 1191        3-5 days a week Large city (> 100,000)                   Antwerpen
#> 1192        6-7 days a week Large city (> 100,000)                      Zinnik
#> 1193        6-7 days a week    Town (5,000-50,000)                     Lanaken
#> 1194        6-7 days a week  City (50,000-100,000)            Wortegem-Petegem
#> 1195 Less than 1 day a week  City (50,000-100,000)                   Charleroi
#> 1196        6-7 days a week    Town (5,000-50,000)                     Beersel
#> 1197        6-7 days a week  City (50,000-100,000)                       Thuin
#> 1198        3-5 days a week Large city (> 100,000)                     Dilbeek
#> 1199 Less than 1 day a week    Town (5,000-50,000)                      Couvin
#> 1200        6-7 days a week    Town (5,000-50,000)                  Buggenhout
#> 1201        6-7 days a week Large city (> 100,000)                    Nassogne
#> 1202        3-5 days a week  City (50,000-100,000)                     Beernem
#> 1203        3-5 days a week Large city (> 100,000)                    Koksijde
#> 1204        6-7 days a week Large city (> 100,000)                      Aalter
#> 1205        6-7 days a week    Town (5,000-50,000)                       Putte
#> 1206        6-7 days a week  City (50,000-100,000)           Marche-en-Famenne
#> 1207        6-7 days a week  City (50,000-100,000)              Saint-Ghislain
#> 1208        6-7 days a week      Village (< 5,000)          Sint-Pieters-Leeuw
#> 1209        6-7 days a week    Town (5,000-50,000)                       Lasne
#> 1210 Less than 1 day a week    Town (5,000-50,000)                 Dendermonde
#> 1211 Less than 1 day a week  City (50,000-100,000)                     Wingene
#> 1212        6-7 days a week  City (50,000-100,000)         La Roche-en-Ardenne
#> 1213        3-5 days a week    Town (5,000-50,000)                    Boechout
#> 1214        3-5 days a week      Village (< 5,000)           Puurs-Sint-Amands
#> 1215        6-7 days a week  City (50,000-100,000)        Saint-Nicolas (Luik)
#> 1216        1-2 days a week  City (50,000-100,000)                      Aalter
#> 1217        3-5 days a week  City (50,000-100,000)                     Stekene
#> 1218        1-2 days a week  City (50,000-100,000)         Frasnes-lez-Anvaing
#> 1219        6-7 days a week Large city (> 100,000)                       Ciney
#> 1220        6-7 days a week Large city (> 100,000)                    Vielsalm
#> 1221        6-7 days a week Large city (> 100,000)                      Lessen
#> 1222        6-7 days a week    Town (5,000-50,000)                     Marchin
#> 1223        3-5 days a week Large city (> 100,000)                 Colfontaine
#> 1224        3-5 days a week  City (50,000-100,000)                 Florenville
#> 1225        6-7 days a week Large city (> 100,000)                      Lommel
#> 1226        6-7 days a week Large city (> 100,000)                       Ukkel
#> 1227        6-7 days a week Large city (> 100,000)                       Zemst
#> 1228        6-7 days a week      Village (< 5,000)                       Engis
#> 1229        6-7 days a week Large city (> 100,000)                       Silly
#> 1230        6-7 days a week Large city (> 100,000)                  Oudsbergen
#> 1231        3-5 days a week  City (50,000-100,000)      Sint-Lambrechts-Woluwe
#> 1232        6-7 days a week Large city (> 100,000)                    Flemalle
#> 1233        1-2 days a week    Town (5,000-50,000)                      Duffel
#> 1234        6-7 days a week    Town (5,000-50,000)                   Rochefort
#> 1235        6-7 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 1236        6-7 days a week Large city (> 100,000)                    Turnhout
#> 1237        3-5 days a week    Town (5,000-50,000)               Tielt (Tielt)
#> 1238        1-2 days a week    Town (5,000-50,000)                 Tielt-Winge
#> 1239        6-7 days a week    Town (5,000-50,000)                  Hoegaarden
#> 1240        6-7 days a week Large city (> 100,000)                     Hasselt
#> 1241        3-5 days a week Large city (> 100,000)                   Antwerpen
#> 1242 Less than 1 day a week    Town (5,000-50,000)              Steenokkerzeel
#> 1243        3-5 days a week Large city (> 100,000)                      Aalter
#> 1244        6-7 days a week Large city (> 100,000)                      Hamoir
#> 1245        1-2 days a week    Town (5,000-50,000)                      Etalle
#> 1246        3-5 days a week    Town (5,000-50,000)                      Lessen
#> 1247        1-2 days a week  City (50,000-100,000)                       Namen
#> 1248        6-7 days a week  City (50,000-100,000)                    Oostende
#> 1249        1-2 days a week Large city (> 100,000)                   Kortemark
#> 1250 Less than 1 day a week Large city (> 100,000)                    Walcourt
#> 1251        6-7 days a week    Town (5,000-50,000)              Saint-Ghislain
#> 1252        3-5 days a week Large city (> 100,000)                    Wevelgem
#> 1253        6-7 days a week Large city (> 100,000)                    Tongeren
#> 1254        3-5 days a week Large city (> 100,000)                  Schaarbeek
#> 1255 Less than 1 day a week    Town (5,000-50,000)                         Spa
#> 1256        6-7 days a week  City (50,000-100,000)                      Durbuy
#> 1257        6-7 days a week  City (50,000-100,000)                 Denderleeuw
#> 1258 Less than 1 day a week  City (50,000-100,000)                       Waver
#> 1259        1-2 days a week  City (50,000-100,000)                        Amel
#> 1260        6-7 days a week    Town (5,000-50,000)                        Bree
#> 1261        6-7 days a week  City (50,000-100,000)                     Fleurus
#> 1262        6-7 days a week Large city (> 100,000)          Jemeppe-sur-Sambre
#> 1263        1-2 days a week    Town (5,000-50,000)                   Charleroi
#> 1264        6-7 days a week  City (50,000-100,000)                  Oudenaarde
#> 1265        3-5 days a week    Town (5,000-50,000)                      Aarlen
#> 1266        1-2 days a week Large city (> 100,000)                        Luik
#> 1267        6-7 days a week Large city (> 100,000)               Komen-Waasten
#> 1268        6-7 days a week Large city (> 100,000)                      Raeren
#> 1269        6-7 days a week Large city (> 100,000)                   Antwerpen
#> 1270        6-7 days a week Large city (> 100,000)               Froidchapelle
#> 1271        6-7 days a week  City (50,000-100,000)                   Antwerpen
#> 1272        6-7 days a week Large city (> 100,000)                       Lille
#> 1273        6-7 days a week Large city (> 100,000)             Moerbeke (Gent)
#> 1274        1-2 days a week Large city (> 100,000)                      Wervik
#> 1275                  Never  City (50,000-100,000)                    Walcourt
#> 1276        6-7 days a week Large city (> 100,000)                      Wellen
#> 1277        3-5 days a week Large city (> 100,000)                      Deinze
#> 1278        6-7 days a week Large city (> 100,000)                     Doornik
#> 1279        6-7 days a week      Village (< 5,000)                     Zoersel
#> 1280 Less than 1 day a week    Town (5,000-50,000)                    Lievegem
#> 1281        6-7 days a week    Town (5,000-50,000)                      Bergen
#> 1282        6-7 days a week    Town (5,000-50,000)                  Heuvelland
#> 1283        6-7 days a week    Town (5,000-50,000)                   Pepinster
#> 1284        6-7 days a week Large city (> 100,000)                     Doornik
#> 1285        1-2 days a week    Town (5,000-50,000)                    Westerlo
#> 1286        6-7 days a week    Town (5,000-50,000)                     Lebbeke
#> 1287        6-7 days a week  City (50,000-100,000)                  Oosterzele
#> 1288        6-7 days a week  City (50,000-100,000)                     Seraing
#> 1289        6-7 days a week Large city (> 100,000)                         Ham
#> 1290        6-7 days a week  City (50,000-100,000)                 Waasmunster
#> 1291        3-5 days a week Large city (> 100,000)                  Galmaarden
#> 1292        6-7 days a week Large city (> 100,000)                      Aarlen
#> 1293        6-7 days a week  City (50,000-100,000)                       Waver
#> 1294        6-7 days a week    Town (5,000-50,000)            Mont-de-l'Enclus
#> 1295        1-2 days a week Large city (> 100,000)                    Kortrijk
#> 1296        6-7 days a week  City (50,000-100,000)                       Rumst
#> 1297        6-7 days a week    Town (5,000-50,000)                     Jabbeke
#> 1298        6-7 days a week Large city (> 100,000)         Villers-Le-Bouillet
#> 1299        3-5 days a week Large city (> 100,000)                  Plombieres
#> 1300        6-7 days a week    Town (5,000-50,000)                      Brugge
#> 1301        3-5 days a week    Town (5,000-50,000)                    Oostende
#> 1302        6-7 days a week  City (50,000-100,000)                      Tinlot
#> 1303        1-2 days a week    Town (5,000-50,000)                    Wevelgem
#> 1304        6-7 days a week    Town (5,000-50,000)                     Eghezee
#> 1305        3-5 days a week Large city (> 100,000)                     Doornik
#> 1306        6-7 days a week    Town (5,000-50,000)                     Antoing
#> 1307        1-2 days a week Large city (> 100,000)                   Charleroi
#> 1308        6-7 days a week Large city (> 100,000)     Halle (Halle-Vilvoorde)
#> 1309        6-7 days a week    Town (5,000-50,000)                   Gerpinnes
#> 1310        6-7 days a week Large city (> 100,000)                      Leuven
#> 1311        6-7 days a week Large city (> 100,000)                      Binche
#> 1312        1-2 days a week      Village (< 5,000)                    Hulshout
#> 1313        1-2 days a week  City (50,000-100,000)                    Stoumont
#> 1314        6-7 days a week Large city (> 100,000)             's Gravenbrakel
#> 1315        3-5 days a week Large city (> 100,000)                      Gavere
#> 1316        1-2 days a week    Town (5,000-50,000)                     Herstal
#> 1317 Less than 1 day a week  City (50,000-100,000)        Houthalen-Helchteren
#> 1318        6-7 days a week    Town (5,000-50,000)                      Beerse
#> 1319 Less than 1 day a week Large city (> 100,000)                      Staden
#> 1320        6-7 days a week    Town (5,000-50,000)                     Dilbeek
#> 1321 Less than 1 day a week Large city (> 100,000)           Marche-en-Famenne
#> 1322        6-7 days a week Large city (> 100,000)                       Waver
#> 1323        6-7 days a week    Town (5,000-50,000)            Mont-de-l'Enclus
#> 1324        6-7 days a week Large city (> 100,000)                  Buggenhout
#> 1325        1-2 days a week Large city (> 100,000)                     Doische
#> 1326        1-2 days a week  City (50,000-100,000)                    De Pinte
#> 1327        6-7 days a week  City (50,000-100,000)                      Binche
#> 1328        6-7 days a week    Town (5,000-50,000)                       Yvoir
#> 1329        6-7 days a week  City (50,000-100,000)      Sint-Lambrechts-Woluwe
#> 1330        6-7 days a week Large city (> 100,000)                     Genappe
#> 1331        1-2 days a week Large city (> 100,000)                  Bekkevoort
#> 1332        6-7 days a week    Town (5,000-50,000)                      Duffel
#> 1333        1-2 days a week Large city (> 100,000)                   Kortemark
#> 1334        1-2 days a week  City (50,000-100,000)                   Merelbeke
#> 1335        6-7 days a week  City (50,000-100,000)                 Hoogstraten
#> 1336        6-7 days a week Large city (> 100,000)                   Wommelgem
#> 1337        6-7 days a week  City (50,000-100,000)                   Bonheiden
#> 1338        6-7 days a week  City (50,000-100,000)                     Evergem
#> 1339        3-5 days a week    Town (5,000-50,000)                    Estinnes
#> 1340        3-5 days a week    Town (5,000-50,000)                  Keerbergen
#> 1341        6-7 days a week    Town (5,000-50,000)                 Ecaussinnes
#> 1342        6-7 days a week Large city (> 100,000)                       Temse
#> 1343        1-2 days a week Large city (> 100,000)                   Antwerpen
#> 1344        1-2 days a week    Town (5,000-50,000)                     Herselt
#> 1345        6-7 days a week Large city (> 100,000)                      Landen
#> 1346 Less than 1 day a week    Town (5,000-50,000)                   Havelange
#> 1347        6-7 days a week Large city (> 100,000)                      Deinze
#> 1348        6-7 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 1349        6-7 days a week    Town (5,000-50,000)                       Ieper
#> 1350        6-7 days a week Large city (> 100,000)              Saint-Ghislain
#> 1351        6-7 days a week Large city (> 100,000)                       Jette
#> 1352 Less than 1 day a week Large city (> 100,000)                     Brussel
#> 1353        6-7 days a week  City (50,000-100,000)               Aalst (Aalst)
#> 1354        6-7 days a week  City (50,000-100,000)                      Leuven
#> 1355        6-7 days a week  City (50,000-100,000)                      Bergen
#> 1356 Less than 1 day a week    Town (5,000-50,000)                      Laarne
#> 1357        6-7 days a week Large city (> 100,000)                       Waver
#> 1358        3-5 days a week    Town (5,000-50,000)                    Paliseul
#> 1359        6-7 days a week    Town (5,000-50,000)                      Binche
#> 1360        6-7 days a week    Town (5,000-50,000)                     Evergem
#> 1361 Less than 1 day a week    Town (5,000-50,000)                       Herve
#> 1362        1-2 days a week      Village (< 5,000)                      Leuven
#> 1363        1-2 days a week Large city (> 100,000)                         Mol
#> 1364        6-7 days a week Large city (> 100,000)                     Hasselt
#> 1365        6-7 days a week    Town (5,000-50,000)        Houthalen-Helchteren
#> 1366        6-7 days a week    Town (5,000-50,000)                       Menen
#> 1367        6-7 days a week Large city (> 100,000)                    Beringen
#> 1368        6-7 days a week    Town (5,000-50,000)                       Meise
#> 1369        6-7 days a week Large city (> 100,000)                      Ternat
#> 1370        1-2 days a week    Town (5,000-50,000)                    Zaventem
#> 1371        6-7 days a week Large city (> 100,000)                     Waregem
#> 1372        1-2 days a week Large city (> 100,000)                Knokke-Heist
#> 1373        6-7 days a week Large city (> 100,000)         Villers-Le-Bouillet
#> 1374        6-7 days a week Large city (> 100,000)                      Bilzen
#> 1375        6-7 days a week    Town (5,000-50,000)                     Beloeil
#> 1376        6-7 days a week      Village (< 5,000)                    Geetbets
#> 1377        1-2 days a week Large city (> 100,000)               Pont-a-Celles
#> 1378        6-7 days a week Large city (> 100,000)                     Gedinne
#> 1379        1-2 days a week Large city (> 100,000)               Aalst (Aalst)
#> 1380        6-7 days a week Large city (> 100,000)                      Staden
#> 1381        6-7 days a week Large city (> 100,000)                    Affligem
#> 1382 Less than 1 day a week    Town (5,000-50,000)                     Doornik
#> 1383        6-7 days a week  City (50,000-100,000)                       Silly
#> 1384        1-2 days a week    Town (5,000-50,000)                   Frameries
#> 1385        6-7 days a week Large city (> 100,000)                    Paliseul
#> 1386        6-7 days a week Large city (> 100,000)                    Lievegem
#> 1387        6-7 days a week    Town (5,000-50,000)           Puurs-Sint-Amands
#> 1388 Less than 1 day a week      Village (< 5,000)                       Ieper
#> 1389        1-2 days a week Large city (> 100,000)                    Waterloo
#> 1390        6-7 days a week Large city (> 100,000)                        Genk
#> 1391        6-7 days a week    Town (5,000-50,000)                       Libin
#> 1392        3-5 days a week    Town (5,000-50,000)                    Koksijde
#> 1393        3-5 days a week Large city (> 100,000)                     De Haan
#> 1394        6-7 days a week Large city (> 100,000)                      Lessen
#> 1395        6-7 days a week      Village (< 5,000)                    Meerhout
#> 1396        6-7 days a week    Town (5,000-50,000)                  Heuvelland
#> 1397        6-7 days a week  City (50,000-100,000)                       Lille
#> 1398        6-7 days a week    Town (5,000-50,000)                  Oosterzele
#> 1399        1-2 days a week Large city (> 100,000)                     Herstal
#> 1400        6-7 days a week    Town (5,000-50,000)                       Namen
#> 1401        6-7 days a week  City (50,000-100,000)                    Soumagne
#> 1402        6-7 days a week    Town (5,000-50,000)          Sint-Pieters-Leeuw
#> 1403                  Never    Town (5,000-50,000)                        Luik
#> 1404        1-2 days a week  City (50,000-100,000)                     Stekene
#> 1405        3-5 days a week  City (50,000-100,000)                         Ham
#> 1406        3-5 days a week Large city (> 100,000)               Vaux-sur-Sure
#> 1407        3-5 days a week Large city (> 100,000)                  Kortenberg
#> 1408        6-7 days a week Large city (> 100,000)                     Weismes
#> 1409        3-5 days a week      Village (< 5,000)                    Kortrijk
#> 1410 Less than 1 day a week Large city (> 100,000)           Marche-en-Famenne
#> 1411        6-7 days a week  City (50,000-100,000)                    Floreffe
#> 1412        6-7 days a week  City (50,000-100,000)                       Habay
#> 1413 Less than 1 day a week Large city (> 100,000)                      Dalhem
#> 1414        6-7 days a week Large city (> 100,000)                        Genk
#> 1415                  Never Large city (> 100,000)                     Malmedy
#> 1416        6-7 days a week Large city (> 100,000)                      Blegny
#> 1417        6-7 days a week Large city (> 100,000)                        Geel
#> 1418 Less than 1 day a week    Town (5,000-50,000)                     Berlaar
#> 1419        6-7 days a week      Village (< 5,000)                   Ramillies
#> 1420        6-7 days a week      Village (< 5,000)                      Aarlen
#> 1421 Less than 1 day a week Large city (> 100,000)                    Beaumont
#> 1422        6-7 days a week Large city (> 100,000)                 Kluisbergen
#> 1423        6-7 days a week Large city (> 100,000)                  Orp-Jauche
#> 1424 Less than 1 day a week    Town (5,000-50,000)                      Chimay
#> 1425        6-7 days a week    Town (5,000-50,000)                    Overijse
#> 1426        3-5 days a week Large city (> 100,000)                   Antwerpen
#> 1427        1-2 days a week    Town (5,000-50,000)                    Assenede
#> 1428        6-7 days a week Large city (> 100,000)                       Libin
#> 1429        6-7 days a week Large city (> 100,000)                   Poperinge
#> 1430        6-7 days a week Large city (> 100,000)                      Leuven
#> 1431        6-7 days a week Large city (> 100,000)                      Gesves
#> 1432        1-2 days a week Large city (> 100,000)                      Blegny
#> 1433        6-7 days a week    Town (5,000-50,000)                   Roeselare
#> 1434        6-7 days a week    Town (5,000-50,000)                      Lessen
#> 1435        3-5 days a week  City (50,000-100,000)                    Oostkamp
#> 1436        6-7 days a week Large city (> 100,000)                     Lokeren
#> 1437        6-7 days a week    Town (5,000-50,000)                       Meise
#> 1438        1-2 days a week  City (50,000-100,000)                      Gistel
#> 1439        1-2 days a week Large city (> 100,000)                   Gerpinnes
#> 1440        1-2 days a week  City (50,000-100,000)                    Hulshout
#> 1441        6-7 days a week    Town (5,000-50,000)                    Zaventem
#> 1442        6-7 days a week    Town (5,000-50,000)                    Tongeren
#> 1443        3-5 days a week      Village (< 5,000)                   Quaregnon
#> 1444        6-7 days a week Large city (> 100,000)                      Nijvel
#> 1445        6-7 days a week Large city (> 100,000)                      Deinze
#> 1446        3-5 days a week Large city (> 100,000)                     Nandrin
#> 1447        6-7 days a week  City (50,000-100,000)                   Antwerpen
#> 1448        6-7 days a week Large city (> 100,000)                      Binche
#> 1449        6-7 days a week  City (50,000-100,000)                Maasmechelen
#> 1450        6-7 days a week  City (50,000-100,000)                    Overijse
#> 1451        3-5 days a week      Village (< 5,000)                      Laarne
#> 1452        3-5 days a week Large city (> 100,000)               Pont-a-Celles
#> 1453        6-7 days a week    Town (5,000-50,000)                       Essen
#> 1454        6-7 days a week Large city (> 100,000)                    Tervuren
#> 1455        6-7 days a week Large city (> 100,000)                      Bergen
#> 1456        6-7 days a week    Town (5,000-50,000)               Vaux-sur-Sure
#> 1457        1-2 days a week  City (50,000-100,000)                      Bergen
#> 1458        3-5 days a week  City (50,000-100,000)                     Kruisem
#> 1459        1-2 days a week    Town (5,000-50,000)                      Brecht
#> 1460        6-7 days a week      Village (< 5,000)                    Kortrijk
#> 1461        6-7 days a week Large city (> 100,000)                 Sivry-Rance
#> 1462        6-7 days a week  City (50,000-100,000)          Libramont-Chevigny
#> 1463        6-7 days a week Large city (> 100,000)                     Bevekom
#> 1464        3-5 days a week    Town (5,000-50,000)                     Schilde
#> 1465        3-5 days a week    Town (5,000-50,000)                        Gent
#> 1466 Less than 1 day a week  City (50,000-100,000)                   Zandhoven
#> 1467                  Never Large city (> 100,000)                   Ferrieres
#> 1468        3-5 days a week Large city (> 100,000)        Houthalen-Helchteren
#> 1469        6-7 days a week Large city (> 100,000)                 Sambreville
#> 1470        6-7 days a week    Town (5,000-50,000)                      Ninove
#> 1471        1-2 days a week    Town (5,000-50,000)                      Ninove
#> 1472 Less than 1 day a week    Town (5,000-50,000)                  Willebroek
#> 1473        6-7 days a week    Town (5,000-50,000)                      Aarlen
#> 1474        3-5 days a week    Town (5,000-50,000)              Heusden-Zolder
#> 1475        6-7 days a week    Town (5,000-50,000)                     Jurbise
#> 1476 Less than 1 day a week      Village (< 5,000)                     Eghezee
#> 1477        1-2 days a week    Town (5,000-50,000)                     Waregem
#> 1478        1-2 days a week    Town (5,000-50,000)           Vresse-sur-Semois
#> 1479        6-7 days a week      Village (< 5,000)                     Eghezee
#> 1480        6-7 days a week Large city (> 100,000)              Saint-Ghislain
#> 1481        3-5 days a week Large city (> 100,000)                       Ciney
#> 1482        6-7 days a week    Town (5,000-50,000)                    Wevelgem
#> 1483 Less than 1 day a week    Town (5,000-50,000)                    Tongeren
#> 1484        6-7 days a week    Town (5,000-50,000)                        Geel
#> 1485        6-7 days a week    Town (5,000-50,000)                       Libin
#> 1486        1-2 days a week Large city (> 100,000)                      Leuven
#> 1487                  Never Large city (> 100,000)             Fosses-la-Ville
#> 1488        3-5 days a week    Town (5,000-50,000)                    Walcourt
#> 1489        6-7 days a week Large city (> 100,000)   Neufchateau (Neufchateau)
#> 1490        6-7 days a week  City (50,000-100,000)                      Brakel
#> 1491        6-7 days a week Large city (> 100,000)         Sint-Agatha-Berchem
#> 1492        6-7 days a week Large city (> 100,000)                  Anderlecht
#> 1493        6-7 days a week Large city (> 100,000)                      Wellin
#> 1494        6-7 days a week Large city (> 100,000)                       Wanze
#> 1495 Less than 1 day a week    Town (5,000-50,000)                     Berlare
#> 1496        6-7 days a week Large city (> 100,000)                    Zwevegem
#> 1497        6-7 days a week Large city (> 100,000)                       Chiny
#> 1498        1-2 days a week  City (50,000-100,000)                    Chatelet
#> 1499        6-7 days a week Large city (> 100,000)                     Doornik
#> 1500        6-7 days a week Large city (> 100,000)                    Roosdaal
#> 1501        6-7 days a week Large city (> 100,000)              Saint-Ghislain
#> 1502        6-7 days a week      Village (< 5,000)                    Vielsalm
#> 1503        6-7 days a week Large city (> 100,000)                Leopoldsburg
#> 1504        6-7 days a week    Town (5,000-50,000)              Dilsen-Stokkem
#> 1505        6-7 days a week    Town (5,000-50,000)                    Borgloon
#> 1506        3-5 days a week Large city (> 100,000)                    Westerlo
#> 1507        6-7 days a week    Town (5,000-50,000)                        Amay
#> 1508        6-7 days a week Large city (> 100,000)                  Oosterzele
#> 1509 Less than 1 day a week    Town (5,000-50,000)                        Asse
#> 1510        6-7 days a week    Town (5,000-50,000)          Jemeppe-sur-Sambre
#> 1511        1-2 days a week  City (50,000-100,000)                    Aarschot
#> 1512        3-5 days a week    Town (5,000-50,000)                    Bertogne
#> 1513        6-7 days a week  City (50,000-100,000)                      Deinze
#> 1514        6-7 days a week Large city (> 100,000)              Geraardsbergen
#> 1515        1-2 days a week Large city (> 100,000)                     Beloeil
#> 1516        1-2 days a week Large city (> 100,000)              Dilsen-Stokkem
#> 1517        6-7 days a week    Town (5,000-50,000)                   Charleroi
#> 1518        3-5 days a week Large city (> 100,000)                    Holsbeek
#> 1519        6-7 days a week      Village (< 5,000)                        Zele
#> 1520        1-2 days a week Large city (> 100,000)                      Brecht
#> 1521        6-7 days a week Large city (> 100,000)                   Momignies
#> 1522        6-7 days a week    Town (5,000-50,000)                  Anderlecht
#> 1523        1-2 days a week    Town (5,000-50,000)                        Zele
#> 1524        1-2 days a week    Town (5,000-50,000)       Langemark-Poelkapelle
#> 1525                  Never Large city (> 100,000)                      Tienen
#> 1526        6-7 days a week  City (50,000-100,000)         Sint-Agatha-Berchem
#> 1527        3-5 days a week Large city (> 100,000)                        Luik
#> 1528        6-7 days a week  City (50,000-100,000)                     Lubbeek
#> 1529        3-5 days a week    Town (5,000-50,000)                    Tongeren
#> 1530        6-7 days a week Large city (> 100,000)                        Lede
#> 1531        1-2 days a week Large city (> 100,000)                      Durbuy
#> 1532        1-2 days a week Large city (> 100,000)                   Boutersem
#> 1533        6-7 days a week  City (50,000-100,000)                       Quevy
#> 1534        6-7 days a week    Town (5,000-50,000)                 Middelkerke
#> 1535        6-7 days a week    Town (5,000-50,000)                       Trooz
#> 1536        1-2 days a week Large city (> 100,000)                       Ronse
#> 1537        6-7 days a week Large city (> 100,000)                      Brugge
#> 1538        3-5 days a week    Town (5,000-50,000)                        Genk
#> 1539        6-7 days a week Large city (> 100,000)                      Erezee
#> 1540        6-7 days a week Large city (> 100,000)       Scherpenheuvel-Zichem
#> 1541                  Never    Town (5,000-50,000)                     Herstal
#> 1542        3-5 days a week    Town (5,000-50,000)                        Dour
#> 1543        1-2 days a week Large city (> 100,000)                       Putte
#> 1544        6-7 days a week Large city (> 100,000)                      Lummen
#> 1545        6-7 days a week Large city (> 100,000)                      Lommel
#> 1546        6-7 days a week Large city (> 100,000)                      Brugge
#> 1547        6-7 days a week Large city (> 100,000)                        Luik
#> 1548        6-7 days a week Large city (> 100,000)                        Lede
#> 1549                  Never  City (50,000-100,000)                    Zottegem
#> 1550        6-7 days a week    Town (5,000-50,000)                    Paliseul
#> 1551        6-7 days a week Large city (> 100,000)               Philippeville
#> 1552        6-7 days a week  City (50,000-100,000)                 Eigenbrakel
#> 1553        3-5 days a week Large city (> 100,000)                 Middelkerke
#> 1554        3-5 days a week    Town (5,000-50,000)                     Lokeren
#> 1555        1-2 days a week    Town (5,000-50,000)                    Haaltert
#> 1556        6-7 days a week  City (50,000-100,000)                    Kruibeke
#> 1557        6-7 days a week    Town (5,000-50,000)                        Pelt
#> 1558        6-7 days a week Large city (> 100,000)                   Antwerpen
#> 1559        6-7 days a week    Town (5,000-50,000)                    Aarschot
#> 1560        1-2 days a week    Town (5,000-50,000)                     Leglise
#> 1561        6-7 days a week Large city (> 100,000)                  Oudsbergen
#> 1562        6-7 days a week Large city (> 100,000)                       Zemst
#> 1563        1-2 days a week Large city (> 100,000)                      Tellin
#> 1564        6-7 days a week    Town (5,000-50,000)                     Seraing
#> 1565        6-7 days a week  City (50,000-100,000)                    Kaprijke
#> 1566        6-7 days a week  City (50,000-100,000)                       Dison
#> 1567 Less than 1 day a week Large city (> 100,000)                      Edegem
#> 1568        6-7 days a week      Village (< 5,000)                       Ciney
#> 1569        6-7 days a week Large city (> 100,000)                       Ukkel
#> 1570        3-5 days a week Large city (> 100,000)                      Elzele
#> 1571        6-7 days a week Large city (> 100,000)                 Eigenbrakel
#> 1572        6-7 days a week    Town (5,000-50,000)                  Anderlecht
#> 1573        3-5 days a week  City (50,000-100,000)                    Juprelle
#> 1574        6-7 days a week Large city (> 100,000)                   Wielsbeke
#> 1575        3-5 days a week      Village (< 5,000)                     Brussel
#> 1576        3-5 days a week Large city (> 100,000)                       Gooik
#> 1577        1-2 days a week Large city (> 100,000)                     Seraing
#> 1578 Less than 1 day a week Large city (> 100,000)                     Dilbeek
#> 1579        3-5 days a week    Town (5,000-50,000)                     Hasselt
#> 1580        6-7 days a week Large city (> 100,000)                       Essen
#> 1581 Less than 1 day a week    Town (5,000-50,000)                    Walcourt
#> 1582 Less than 1 day a week Large city (> 100,000)                        Luik
#> 1583        6-7 days a week Large city (> 100,000)                      Bilzen
#> 1584        6-7 days a week  City (50,000-100,000)                     Brussel
#> 1585        6-7 days a week Large city (> 100,000)                 Rijkevorsel
#> 1586        6-7 days a week Large city (> 100,000)                      Ninove
#> 1587 Less than 1 day a week      Village (< 5,000)                     Laakdal
#> 1588        1-2 days a week  City (50,000-100,000)                    Soumagne
#> 1589        6-7 days a week Large city (> 100,000)                       Dison
#> 1590        6-7 days a week Large city (> 100,000)                    Zedelgem
#> 1591        3-5 days a week  City (50,000-100,000)                    Glabbeek
#> 1592        6-7 days a week Large city (> 100,000)                   Diksmuide
#> 1593 Less than 1 day a week Large city (> 100,000)                      Gistel
#> 1594        3-5 days a week      Village (< 5,000)                    Borgworm
#> 1595        6-7 days a week    Town (5,000-50,000)                      Brugge
#> 1596        6-7 days a week  City (50,000-100,000)                 Eigenbrakel
#> 1597        6-7 days a week  City (50,000-100,000)      Beveren (Sint-Niklaas)
#> 1598        6-7 days a week Large city (> 100,000)               Aalst (Aalst)
#> 1599        6-7 days a week Large city (> 100,000)                  Oudenaarde
#> 1600        6-7 days a week    Town (5,000-50,000)                       Zemst
#> 1601        3-5 days a week Large city (> 100,000)                    Walcourt
#> 1602        1-2 days a week    Town (5,000-50,000)                     Schoten
#> 1603        6-7 days a week Large city (> 100,000)                  Bastenaken
#> 1604        6-7 days a week  City (50,000-100,000)                   Kortemark
#> 1605        1-2 days a week Large city (> 100,000)                    Vielsalm
#> 1606        6-7 days a week    Town (5,000-50,000)                   Moeskroen
#> 1607        3-5 days a week    Town (5,000-50,000)                       Theux
#> 1608        6-7 days a week Large city (> 100,000)                       Balen
#> 1609        6-7 days a week    Town (5,000-50,000)                     Lubbeek
#> 1610        6-7 days a week    Town (5,000-50,000)                    Tongeren
#> 1611        1-2 days a week  City (50,000-100,000)                 Welkenraedt
#> 1612        6-7 days a week Large city (> 100,000)                       Retie
#> 1613        6-7 days a week Large city (> 100,000)             Fosses-la-Ville
#> 1614        1-2 days a week    Town (5,000-50,000)                   Beauraing
#> 1615        6-7 days a week Large city (> 100,000)                        Amel
#> 1616        6-7 days a week    Town (5,000-50,000)                      Dessel
#> 1617 Less than 1 day a week    Town (5,000-50,000)                  Diepenbeek
#> 1618        6-7 days a week  City (50,000-100,000)                     Evergem
#> 1619        6-7 days a week    Town (5,000-50,000)                      Bergen
#> 1620 Less than 1 day a week      Village (< 5,000)                     Seneffe
#> 1621        6-7 days a week Large city (> 100,000)                  Schaarbeek
#> 1622        6-7 days a week  City (50,000-100,000)                        Gent
#> 1623        1-2 days a week    Town (5,000-50,000)                   Antwerpen
#> 1624        1-2 days a week    Town (5,000-50,000)                 Kluisbergen
#> 1625        6-7 days a week Large city (> 100,000)     Saint-Georges-sur-Meuse
#> 1626        3-5 days a week Large city (> 100,000)            Wortegem-Petegem
#> 1627        6-7 days a week Large city (> 100,000)                       Namen
#> 1628        3-5 days a week    Town (5,000-50,000)                    Overijse
#> 1629        6-7 days a week    Town (5,000-50,000)                      Lobbes
#> 1630        3-5 days a week Large city (> 100,000)                       Theux
#> 1631        6-7 days a week Large city (> 100,000)                     Hannuit
#> 1632        6-7 days a week  City (50,000-100,000)                 Waasmunster
#> 1633        6-7 days a week Large city (> 100,000)                      Riemst
#> 1634        6-7 days a week Large city (> 100,000)     Halle (Halle-Vilvoorde)
#> 1635        6-7 days a week Large city (> 100,000)                    Vielsalm
#> 1636        6-7 days a week Large city (> 100,000)                       Awans
#> 1637        1-2 days a week    Town (5,000-50,000)                   Anderlues
#> 1638        1-2 days a week  City (50,000-100,000)                    Beringen
#> 1639        6-7 days a week Large city (> 100,000)                      Bergen
#> 1640        6-7 days a week    Town (5,000-50,000)                     Incourt
#> 1641        1-2 days a week  City (50,000-100,000)                   Terhulpen
#> 1642        6-7 days a week Large city (> 100,000)                      Zinnik
#> 1643        1-2 days a week Large city (> 100,000)                     Hasselt
#> 1644        3-5 days a week Large city (> 100,000)                       Ciney
#> 1645        6-7 days a week      Village (< 5,000)                   Charleroi
#> 1646        6-7 days a week Large city (> 100,000)                  Heuvelland
#> 1647        1-2 days a week    Town (5,000-50,000)                   Kasterlee
#> 1648        6-7 days a week  City (50,000-100,000)                       Habay
#> 1649        6-7 days a week    Town (5,000-50,000)                      Lommel
#> 1650        6-7 days a week Large city (> 100,000)                 Dendermonde
#> 1651        6-7 days a week Large city (> 100,000)                    Turnhout
#> 1652        6-7 days a week Large city (> 100,000)                      Brakel
#> 1653 Less than 1 day a week    Town (5,000-50,000)                   Gerpinnes
#> 1654        6-7 days a week Large city (> 100,000)                        Dour
#> 1655        6-7 days a week Large city (> 100,000)         Watermaal-Bosvoorde
#> 1656        1-2 days a week Large city (> 100,000)                    De Pinte
#> 1657        6-7 days a week    Town (5,000-50,000)                   Quaregnon
#> 1658        6-7 days a week    Town (5,000-50,000)                 Florenville
#> 1659        6-7 days a week      Village (< 5,000)                    Oostende
#> 1660        6-7 days a week Large city (> 100,000)                 Hoogstraten
#> 1661        6-7 days a week  City (50,000-100,000)                Sint-Truiden
#> 1662        6-7 days a week    Town (5,000-50,000)      Sint-Lambrechts-Woluwe
#> 1663        3-5 days a week      Village (< 5,000)                    Beringen
#> 1664        6-7 days a week    Town (5,000-50,000)                   Merksplas
#> 1665        6-7 days a week    Town (5,000-50,000)                  Orp-Jauche
#> 1666        1-2 days a week  City (50,000-100,000)              Geraardsbergen
#> 1667        1-2 days a week Large city (> 100,000)                    Bertogne
#> 1668        1-2 days a week Large city (> 100,000)                      Aalter
#> 1669        6-7 days a week Large city (> 100,000)                  Wuustwezel
#> 1670        6-7 days a week    Town (5,000-50,000)                      Bergen
#> 1671        6-7 days a week    Town (5,000-50,000)             Moerbeke (Gent)
#> 1672        1-2 days a week  City (50,000-100,000)                      Bilzen
#> 1673        6-7 days a week    Town (5,000-50,000)                    Oostende
#> 1674        3-5 days a week Large city (> 100,000)                      Virton
#> 1675        3-5 days a week Large city (> 100,000)                      Blegny
#> 1676        6-7 days a week    Town (5,000-50,000)                      Elzele
#> 1677        1-2 days a week Large city (> 100,000)                     Kinrooi
#> 1678 Less than 1 day a week Large city (> 100,000)                   Kortessem
#> 1679        6-7 days a week      Village (< 5,000)                       Gooik
#> 1680        6-7 days a week Large city (> 100,000)                     Dilbeek
#> 1681        6-7 days a week  City (50,000-100,000)                        Gent
#> 1682        6-7 days a week Large city (> 100,000)                    Gingelom
#> 1683        6-7 days a week    Town (5,000-50,000)                      Wellin
#> 1684        6-7 days a week    Town (5,000-50,000)                    Aarschot
#> 1685        1-2 days a week  City (50,000-100,000)               Kasteelbrakel
#> 1686        3-5 days a week Large city (> 100,000)                   Vilvoorde
#> 1687        6-7 days a week Large city (> 100,000)                  Oosterzele
#> 1688        6-7 days a week    Town (5,000-50,000)                   Dentergem
#> 1689        6-7 days a week    Town (5,000-50,000)                      Aalter
#> 1690        6-7 days a week  City (50,000-100,000)                    Stoumont
#> 1691        1-2 days a week Large city (> 100,000)     Saint-Georges-sur-Meuse
#> 1692        3-5 days a week  City (50,000-100,000)                       Eupen
#> 1693        6-7 days a week Large city (> 100,000)                    Zonhoven
#> 1694        3-5 days a week Large city (> 100,000)                     Walhain
#> 1695        1-2 days a week    Town (5,000-50,000)                    Meerhout
#> 1696        6-7 days a week  City (50,000-100,000)                     Clavier
#> 1697        6-7 days a week  City (50,000-100,000)           Marche-en-Famenne
#> 1698        6-7 days a week Large city (> 100,000)                      Baelen
#> 1699        6-7 days a week    Town (5,000-50,000)                     Lanaken
#> 1700 Less than 1 day a week    Town (5,000-50,000)                    Lievegem
#> 1701        6-7 days a week Large city (> 100,000)                       Itter
#> 1702        6-7 days a week Large city (> 100,000)                      Brugge
#> 1703        6-7 days a week    Town (5,000-50,000)                       Temse
#> 1704        6-7 days a week      Village (< 5,000)               Philippeville
#> 1705        3-5 days a week Large city (> 100,000)                  Wachtebeke
#> 1706        1-2 days a week Large city (> 100,000)                        Geel
#> 1707        6-7 days a week  City (50,000-100,000)                     Kontich
#> 1708        6-7 days a week Large city (> 100,000)                   Zandhoven
#> 1709        3-5 days a week Large city (> 100,000)                    Bertogne
#> 1710        6-7 days a week  City (50,000-100,000)                      Ravels
#> 1711        1-2 days a week    Town (5,000-50,000)          Jemeppe-sur-Sambre
#> 1712        6-7 days a week Large city (> 100,000)                    Chatelet
#> 1713 Less than 1 day a week Large city (> 100,000)                        Luik
#> 1714        6-7 days a week Large city (> 100,000)               Froidchapelle
#> 1715                  Never    Town (5,000-50,000)                     Doornik
#> 1716        6-7 days a week Large city (> 100,000)                    Stavelot
#> 1717        6-7 days a week    Town (5,000-50,000)                     Jabbeke
#> 1718        3-5 days a week Large city (> 100,000)                  La Bruyere
#> 1719        1-2 days a week    Town (5,000-50,000)                        Amel
#> 1720        6-7 days a week Large city (> 100,000)                 Dendermonde
#> 1721        6-7 days a week Large city (> 100,000)       Fexhe-le-Haut-Clocher
#> 1722        6-7 days a week  City (50,000-100,000)                       Menen
#> 1723        6-7 days a week Large city (> 100,000)                      Duffel
#> 1724                  Never    Town (5,000-50,000)                     Lokeren
#> 1725        6-7 days a week  City (50,000-100,000)                      Aalter
#> 1726        6-7 days a week    Town (5,000-50,000)                         Ans
#> 1727        6-7 days a week Large city (> 100,000)                        Gent
#> 1728 Less than 1 day a week    Town (5,000-50,000)         Villers-Le-Bouillet
#> 1729        6-7 days a week    Town (5,000-50,000)                     Kinrooi
#> 1730        6-7 days a week    Town (5,000-50,000)                        Genk
#> 1731        3-5 days a week Large city (> 100,000)                Knokke-Heist
#> 1732        1-2 days a week Large city (> 100,000)        Houthalen-Helchteren
#> 1733        1-2 days a week    Town (5,000-50,000)                    Mechelen
#> 1734        6-7 days a week    Town (5,000-50,000)                  Houffalize
#> 1735        6-7 days a week  City (50,000-100,000)                        Ohey
#> 1736 Less than 1 day a week    Town (5,000-50,000)                      Staden
#> 1737        1-2 days a week Large city (> 100,000)                 La Louviere
#> 1738 Less than 1 day a week      Village (< 5,000)                        Ohey
#> 1739        3-5 days a week Large city (> 100,000)                   Honnelles
#> 1740        6-7 days a week Large city (> 100,000)                   Florennes
#> 1741        3-5 days a week Large city (> 100,000)                        Asse
#> 1742        6-7 days a week Large city (> 100,000)                     Doische
#> 1743        3-5 days a week  City (50,000-100,000)                    Mechelen
#> 1744        6-7 days a week    Town (5,000-50,000)                      Elsene
#> 1745 Less than 1 day a week      Village (< 5,000)                  Morlanwelz
#> 1746        6-7 days a week    Town (5,000-50,000)                      Elsene
#> 1747 Less than 1 day a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 1748        6-7 days a week Large city (> 100,000)                        Pecq
#> 1749        6-7 days a week Large city (> 100,000)                  Sankt Vith
#> 1750        1-2 days a week Large city (> 100,000)                      Ravels
#> 1751        3-5 days a week Large city (> 100,000)                     Rendeux
#> 1752        1-2 days a week Large city (> 100,000)                      Lommel
#> 1753                  Never    Town (5,000-50,000)                   Herentals
#> 1754        6-7 days a week  City (50,000-100,000)                     Zoersel
#> 1755        6-7 days a week  City (50,000-100,000)               Froidchapelle
#> 1756        1-2 days a week  City (50,000-100,000)                    Aywaille
#> 1757        1-2 days a week Large city (> 100,000)                    Zwevegem
#> 1758 Less than 1 day a week Large city (> 100,000)                     Stekene
#> 1759        3-5 days a week  City (50,000-100,000)                    Messancy
#> 1760        1-2 days a week    Town (5,000-50,000)                      Bievre
#> 1761        6-7 days a week    Town (5,000-50,000)                       Heers
#> 1762        1-2 days a week  City (50,000-100,000)         Watermaal-Bosvoorde
#> 1763        6-7 days a week Large city (> 100,000)           Heist-op-den-Berg
#> 1764 Less than 1 day a week    Town (5,000-50,000)                         Mol
#> 1765        6-7 days a week Large city (> 100,000)            Leuze-en-Hainaut
#> 1766        6-7 days a week    Town (5,000-50,000)                      Bievre
#> 1767        6-7 days a week Large city (> 100,000)                      Ravels
#> 1768        6-7 days a week Large city (> 100,000)                    Mechelen
#> 1769        1-2 days a week  City (50,000-100,000)                Knokke-Heist
#> 1770        6-7 days a week Large city (> 100,000)                  Sankt Vith
#> 1771        6-7 days a week    Town (5,000-50,000)                      Wellen
#> 1772        6-7 days a week  City (50,000-100,000)                     Maaseik
#> 1773        3-5 days a week    Town (5,000-50,000) Sint-Niklaas (Sint-Niklaas)
#> 1774        6-7 days a week    Town (5,000-50,000)                   Merelbeke
#> 1775        1-2 days a week    Town (5,000-50,000)                    Beringen
#> 1776        6-7 days a week Large city (> 100,000)                     Hensies
#> 1777        6-7 days a week Large city (> 100,000)                        Bree
#> 1778        6-7 days a week Large city (> 100,000)                    Waterloo
#> 1779        6-7 days a week Large city (> 100,000)                      Laarne
#> 1780        6-7 days a week  City (50,000-100,000)                    Kortrijk
#> 1781        6-7 days a week  City (50,000-100,000)                        Luik
#> 1782        6-7 days a week Large city (> 100,000)        Houthalen-Helchteren
#> 1783        6-7 days a week Large city (> 100,000)                 Tessenderlo
#> 1784        1-2 days a week      Village (< 5,000)                          As
#> 1785        6-7 days a week Large city (> 100,000)                      Nijvel
#> 1786        6-7 days a week      Village (< 5,000)                   Antwerpen
#> 1787        6-7 days a week    Town (5,000-50,000)                      Jalhay
#> 1788        6-7 days a week  City (50,000-100,000)              Dilsen-Stokkem
#> 1789        6-7 days a week Large city (> 100,000)                       Balen
#> 1790        6-7 days a week Large city (> 100,000)                        Bree
#> 1791        6-7 days a week    Town (5,000-50,000)          Sint-Pieters-Leeuw
#> 1792        3-5 days a week Large city (> 100,000)                        Gent
#> 1793        6-7 days a week  City (50,000-100,000)                      Deinze
#> 1794        6-7 days a week Large city (> 100,000)                    Assenede
#> 1795        3-5 days a week Large city (> 100,000)                      Bergen
#> 1796        6-7 days a week    Town (5,000-50,000)                    Chatelet
#> 1797        6-7 days a week    Town (5,000-50,000)                       Ieper
#> 1798        6-7 days a week Large city (> 100,000)                      Etalle
#> 1799        6-7 days a week    Town (5,000-50,000)      Beveren (Sint-Niklaas)
#> 1800        6-7 days a week      Village (< 5,000)                    Westerlo
#> 1801 Less than 1 day a week Large city (> 100,000)     Halle (Halle-Vilvoorde)
#> 1802        6-7 days a week Large city (> 100,000)          Libramont-Chevigny
#> 1803        3-5 days a week      Village (< 5,000)                      Zinnik
#> 1804        6-7 days a week  City (50,000-100,000)           Puurs-Sint-Amands
#> 1805        1-2 days a week  City (50,000-100,000)                      Esneux
#> 1806        6-7 days a week    Town (5,000-50,000)                        Gent
#> 1807        6-7 days a week Large city (> 100,000)                    Vielsalm
#> 1808        6-7 days a week    Town (5,000-50,000)                       Diest
#> 1809 Less than 1 day a week    Town (5,000-50,000)                      Elzele
#> 1810        6-7 days a week Large city (> 100,000)                     Herselt
#> 1811 Less than 1 day a week Large city (> 100,000)                       Herve
#> 1812        1-2 days a week      Village (< 5,000)                      Bergen
#> 1813        1-2 days a week      Village (< 5,000)                    Sprimont
#> 1814        1-2 days a week  City (50,000-100,000)                 Cerfontaine
#> 1815        6-7 days a week      Village (< 5,000)                  Plombieres
#> 1816        1-2 days a week    Town (5,000-50,000)                      Zinnik
#> 1817        3-5 days a week Large city (> 100,000)                        Olne
#> 1818        6-7 days a week  City (50,000-100,000)                        Pelt
#> 1819        6-7 days a week Large city (> 100,000)      Beveren (Sint-Niklaas)
#> 1820        3-5 days a week    Town (5,000-50,000)                  Schaarbeek
#> 1821        6-7 days a week Large city (> 100,000)                     Bertrix
#> 1822        6-7 days a week      Village (< 5,000)                     Doornik
#> 1823        3-5 days a week  City (50,000-100,000)           Fontaine-l'Eveque
#> 1824        3-5 days a week  City (50,000-100,000)                    Aywaille
#> 1825        3-5 days a week    Town (5,000-50,000)            Sint-Gillis-Waas
#> 1826 Less than 1 day a week Large city (> 100,000)            Mont-de-l'Enclus
#> 1827 Less than 1 day a week Large city (> 100,000)                  Grimbergen
#> 1828        1-2 days a week    Town (5,000-50,000)                 Erquelinnes
#> 1829        6-7 days a week Large city (> 100,000)                       Herne
#> 1830        1-2 days a week Large city (> 100,000)                     Doornik
#> 1831        6-7 days a week Large city (> 100,000)                      Rebecq
#> 1832        6-7 days a week    Town (5,000-50,000)                    Kruibeke
#> 1833        1-2 days a week Large city (> 100,000)                   Bullingen
#> 1834        6-7 days a week    Town (5,000-50,000)                    Merchtem
#> 1835        6-7 days a week Large city (> 100,000)                        Gent
#> 1836        6-7 days a week Large city (> 100,000)                    Lievegem
#> 1837        3-5 days a week Large city (> 100,000)                    Gembloux
#> 1838        1-2 days a week Large city (> 100,000)                      Lummen
#> 1839        6-7 days a week Large city (> 100,000)                    Estinnes
#> 1840        3-5 days a week Large city (> 100,000)                  Wuustwezel
#> 1841        6-7 days a week Large city (> 100,000)      Beveren (Sint-Niklaas)
#> 1842        6-7 days a week Large city (> 100,000)                     Waregem
#> 1843        6-7 days a week    Town (5,000-50,000)                      Bornem
#> 1844        6-7 days a week      Village (< 5,000)               Baarle-Hertog
#> 1845        6-7 days a week Large city (> 100,000)                       Dison
#> 1846        1-2 days a week Large city (> 100,000)                    Mechelen
#> 1847        3-5 days a week Large city (> 100,000)                  Kortenberg
#> 1848        6-7 days a week    Town (5,000-50,000)            Sint-Gillis-Waas
#> 1849        6-7 days a week  City (50,000-100,000)                       Lasne
#> 1850        3-5 days a week    Town (5,000-50,000)                        Asse
#> 1851        6-7 days a week  City (50,000-100,000)                   Rochefort
#> 1852        1-2 days a week Large city (> 100,000)             Moerbeke (Gent)
#> 1853        6-7 days a week Large city (> 100,000)                       Namen
#> 1854        6-7 days a week    Town (5,000-50,000)                     Maaseik
#> 1855        3-5 days a week Large city (> 100,000)            Villers-la-Ville
#> 1856        6-7 days a week  City (50,000-100,000)                      Brecht
#> 1857        3-5 days a week Large city (> 100,000)                  Houffalize
#> 1858        6-7 days a week Large city (> 100,000)                  Brasschaat
#> 1859        6-7 days a week  City (50,000-100,000)      Beveren (Sint-Niklaas)
#> 1860 Less than 1 day a week  City (50,000-100,000)               Sint-Laureins
#> 1861        1-2 days a week    Town (5,000-50,000)            Comblain-au-Pont
#> 1862        6-7 days a week Large city (> 100,000)                        Gent
#> 1863        3-5 days a week  City (50,000-100,000)               Chaudfontaine
#> 1864        6-7 days a week  City (50,000-100,000)               Philippeville
#> 1865        6-7 days a week Large city (> 100,000)                    Ichtegem
#> 1866        6-7 days a week    Town (5,000-50,000)                     Berlare
#> 1867        6-7 days a week Large city (> 100,000)                     Andenne
#> 1868        3-5 days a week    Town (5,000-50,000)                   Honnelles
#> 1869        6-7 days a week    Town (5,000-50,000)                     Seneffe
#> 1870        6-7 days a week    Town (5,000-50,000)                 Sambreville
#> 1871        3-5 days a week Large city (> 100,000)                     Fleurus
#> 1872        3-5 days a week Large city (> 100,000)                      Tienen
#> 1873        1-2 days a week Large city (> 100,000)                    Maldegem
#> 1874        6-7 days a week    Town (5,000-50,000)                         Ham
#> 1875        6-7 days a week Large city (> 100,000)                Knokke-Heist
#> 1876        1-2 days a week  City (50,000-100,000)               Sint-Laureins
#> 1877        6-7 days a week Large city (> 100,000)                     Wingene
#> 1878        6-7 days a week    Town (5,000-50,000)                   Pepinster
#> 1879        6-7 days a week Large city (> 100,000)                       Ciney
#> 1880        6-7 days a week    Town (5,000-50,000)                      Aarlen
#> 1881        6-7 days a week Large city (> 100,000)                  Fernelmont
#> 1882        6-7 days a week    Town (5,000-50,000)                    Beringen
#> 1883        6-7 days a week  City (50,000-100,000)                      Binche
#> 1884        3-5 days a week Large city (> 100,000)                   Roeselare
#> 1885 Less than 1 day a week    Town (5,000-50,000)                      Elsene
#> 1886        6-7 days a week    Town (5,000-50,000)              Dilsen-Stokkem
#> 1887        6-7 days a week    Town (5,000-50,000)                     Kontich
#> 1888                  Never Large city (> 100,000)                     Doornik
#> 1889        6-7 days a week  City (50,000-100,000)                      Riemst
#> 1890        6-7 days a week    Town (5,000-50,000)                   Le Roeulx
#> 1891        6-7 days a week    Town (5,000-50,000)                      Etalle
#> 1892        6-7 days a week Large city (> 100,000)                      Wellin
#> 1893        1-2 days a week    Town (5,000-50,000)                    Zedelgem
#> 1894        6-7 days a week Large city (> 100,000)                       Temse
#> 1895        6-7 days a week Large city (> 100,000)                       Habay
#> 1896 Less than 1 day a week Large city (> 100,000)                        Peer
#> 1897        6-7 days a week    Town (5,000-50,000)                    Westerlo
#> 1898 Less than 1 day a week    Town (5,000-50,000)                Knokke-Heist
#> 1899        1-2 days a week Large city (> 100,000)                   Quaregnon
#> 1900        6-7 days a week    Town (5,000-50,000)                      Bilzen
#> 1901        1-2 days a week    Town (5,000-50,000)                     Laakdal
#> 1902        6-7 days a week  City (50,000-100,000)                     Evergem
#> 1903        3-5 days a week  City (50,000-100,000)                        Zele
#> 1904        6-7 days a week Large city (> 100,000)                  Plombieres
#> 1905        6-7 days a week Large city (> 100,000)                       Thuin
#> 1906        6-7 days a week  City (50,000-100,000)                      Deinze
#> 1907        1-2 days a week    Town (5,000-50,000)                    Oostkamp
#> 1908        6-7 days a week    Town (5,000-50,000)                    Meerhout
#> 1909        3-5 days a week Large city (> 100,000)                      Aalter
#> 1910        6-7 days a week Large city (> 100,000)                    Borgworm
#> 1911        6-7 days a week    Town (5,000-50,000)                   Antwerpen
#> 1912        6-7 days a week Large city (> 100,000)              Geraardsbergen
#> 1913        6-7 days a week Large city (> 100,000)                    Turnhout
#> 1914        6-7 days a week Large city (> 100,000)       Fexhe-le-Haut-Clocher
#> 1915        3-5 days a week Large city (> 100,000)                Sint-Truiden
#> 1916        6-7 days a week Large city (> 100,000)                      Lommel
#> 1917        1-2 days a week Large city (> 100,000)                 Eigenbrakel
#> 1918        6-7 days a week  City (50,000-100,000)                      Lierde
#> 1919        6-7 days a week Large city (> 100,000)                       Ciney
#> 1920        6-7 days a week    Town (5,000-50,000)                    Holsbeek
#> 1921        6-7 days a week    Town (5,000-50,000)                       Damme
#> 1922        6-7 days a week Large city (> 100,000)                      Deinze
#> 1923        6-7 days a week Large city (> 100,000)                       Gouvy
#> 1924        6-7 days a week    Town (5,000-50,000)                    Estinnes
#> 1925 Less than 1 day a week    Town (5,000-50,000)                  Wuustwezel
#> 1926        1-2 days a week Large city (> 100,000)                        Bree
#> 1927        6-7 days a week    Town (5,000-50,000)                       Ranst
#> 1928        6-7 days a week    Town (5,000-50,000)                   Harelbeke
#> 1929 Less than 1 day a week  City (50,000-100,000)                     Andenne
#> 1930        1-2 days a week Large city (> 100,000)         La Roche-en-Ardenne
#> 1931        6-7 days a week    Town (5,000-50,000)                      Haacht
#> 1932        6-7 days a week    Town (5,000-50,000)                     Dilbeek
#> 1933 Less than 1 day a week Large city (> 100,000)                   Vilvoorde
#> 1934        6-7 days a week Large city (> 100,000)                      Leuven
#> 1935        6-7 days a week      Village (< 5,000)  Machelen (Halle-Vilvoorde)
#> 1936        6-7 days a week      Village (< 5,000)                   Antwerpen
#> 1937        6-7 days a week    Town (5,000-50,000)                     Hannuit
#> 1938 Less than 1 day a week  City (50,000-100,000)                 Cerfontaine
#> 1939        6-7 days a week    Town (5,000-50,000)                     Kruisem
#> 1940        3-5 days a week    Town (5,000-50,000)                     Braives
#> 1941        6-7 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 1942        3-5 days a week Large city (> 100,000)                   Anderlues
#> 1943        6-7 days a week Large city (> 100,000)      Sint-Lambrechts-Woluwe
#> 1944        6-7 days a week Large city (> 100,000)                   Wasseiges
#> 1945        6-7 days a week Large city (> 100,000)                   Roeselare
#> 1946        6-7 days a week  City (50,000-100,000)                      Brecht
#> 1947        6-7 days a week  City (50,000-100,000)                      Brugge
#> 1948        6-7 days a week Large city (> 100,000)                      Deinze
#> 1949        3-5 days a week  City (50,000-100,000)                      Couvin
#> 1950        3-5 days a week Large city (> 100,000)                  Oudenaarde
#> 1951        6-7 days a week Large city (> 100,000)                    Gembloux
#> 1952 Less than 1 day a week Large city (> 100,000)                   Diksmuide
#> 1953        3-5 days a week Large city (> 100,000)              Grace-Hollogne
#> 1954        1-2 days a week  City (50,000-100,000)                 Middelkerke
#> 1955        6-7 days a week Large city (> 100,000)                      Bertem
#> 1956        3-5 days a week    Town (5,000-50,000)           Heist-op-den-Berg
#> 1957        6-7 days a week Large city (> 100,000)              Dilsen-Stokkem
#> 1958        6-7 days a week    Town (5,000-50,000)                       Anhee
#> 1959        6-7 days a week    Town (5,000-50,000)                    Maldegem
#> 1960        1-2 days a week    Town (5,000-50,000)                   Antwerpen
#> 1961        1-2 days a week Large city (> 100,000)                Saint-Hubert
#> 1962        6-7 days a week      Village (< 5,000)                   Charleroi
#> 1963        6-7 days a week Large city (> 100,000)                 Dendermonde
#> 1964        6-7 days a week    Town (5,000-50,000)                    Wevelgem
#> 1965 Less than 1 day a week    Town (5,000-50,000)                     Evergem
#> 1966        1-2 days a week Large city (> 100,000) Sint-Niklaas (Sint-Niklaas)
#> 1967        6-7 days a week    Town (5,000-50,000)        Kapellen (Antwerpen)
#> 1968        1-2 days a week    Town (5,000-50,000)                  Brasschaat
#> 1969        3-5 days a week Large city (> 100,000)                      Durbuy
#> 1970 Less than 1 day a week Large city (> 100,000)                  Courcelles
#> 1971        6-7 days a week Large city (> 100,000)                      Bergen
#> 1972        1-2 days a week  City (50,000-100,000)                    Assenede
#> 1973        6-7 days a week    Town (5,000-50,000)                      Lessen
#> 1974        6-7 days a week    Town (5,000-50,000)     Chapelle-lez-Herlaimont
#> 1975        6-7 days a week Large city (> 100,000)                    Vielsalm
#> 1976        6-7 days a week Large city (> 100,000)        Kapellen (Antwerpen)
#> 1977        6-7 days a week Large city (> 100,000)                        Lint
#> 1978        6-7 days a week    Town (5,000-50,000)                    Floreffe
#> 1979 Less than 1 day a week  City (50,000-100,000)                  Sankt Vith
#> 1980        1-2 days a week Large city (> 100,000)                 Zwijndrecht
#> 1981        1-2 days a week    Town (5,000-50,000)                    Zwevegem
#> 1982        1-2 days a week Large city (> 100,000)                     Schilde
#> 1983        6-7 days a week      Village (< 5,000)                       Temse
#> 1984 Less than 1 day a week Large city (> 100,000)                   Antwerpen
#> 1985        6-7 days a week    Town (5,000-50,000)                       Zulte
#> 1986        6-7 days a week    Town (5,000-50,000)                   Harelbeke
#> 1987        6-7 days a week Large city (> 100,000)           Heist-op-den-Berg
#> 1988        6-7 days a week Large city (> 100,000)                      Ravels
#> 1989        6-7 days a week    Town (5,000-50,000)                   Brunehaut
#> 1990        6-7 days a week  City (50,000-100,000)                      Lommel
#> 1991        6-7 days a week Large city (> 100,000)           Puurs-Sint-Amands
#> 1992        6-7 days a week Large city (> 100,000)                    Chatelet
#> 1993        6-7 days a week Large city (> 100,000)                   Viroinval
#> 1994 Less than 1 day a week  City (50,000-100,000)                      Tubeke
#> 1995        6-7 days a week  City (50,000-100,000)                 Colfontaine
#> 1996        6-7 days a week    Town (5,000-50,000)                     Bocholt
#> 1997                  Never      Village (< 5,000)                  Keerbergen
#> 1998        6-7 days a week    Town (5,000-50,000)                     Jurbise
#> 1999 Less than 1 day a week    Town (5,000-50,000)              Steenokkerzeel
#> 2000        6-7 days a week Large city (> 100,000)                      Tienen
```

As you can see, most geocoded locations are placed right at the center
of the municipalities. In some cases, they are also placed at the border
or somewhere else. This happens when the geocoder assigns the
municipality name to some place inside the municipality instead of the
municipality boundaries. The exact locations will hence vary depending
on the geocoder used. In any case, the synth dataset, just as many other
survey datasets, can only be *inaccurately geocoded*.

There are (at least) three reasons why inaccurate geocoding is a problem
in spatial analysis:

- Visually, we can only discern around 500 locations although the
  dataset contains 2000 locations. This leads not only to a drastic loss
  of information, it can (in the worst case) even produce biases where a
  much lower sample size is assumed based on the visualizations.

- Practically, many of the locations have a distance of zero towards
  each other. This is especially problematic when working with
  distance-based tools and methods from spatial analysis, such as
  spatial weights matrices, spatial regression, geographically weighted
  regression, cluster detection, interpolation, street routing, or
  simply linking respondent locations to their geographic context (say,
  their distances to the nearest hospital).

- Theoretically, respondent locations are biased towards the center of
  their administrative district. Generally, but also with regards to
  methodological problems like the MAUP (modifiable areal unit problem),
  this is likely not where people in the area live let alone the
  respondents. Depending on the size of the areal unit and what you want
  to do with the data, this can be a serious issue.
