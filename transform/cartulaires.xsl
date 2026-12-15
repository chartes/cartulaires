<?xml version="1.0" encoding="UTF-8"?>
<xsl:transform version="1.1" 
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns="http://www.w3.org/1999/xhtml"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  xmlns:dts="https://w3id.org/dts/api#"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:edt="urn:cartu-edition"
  xmlns:cartu="urn:cartu"
  xmlns:chr="urn:cartu-tableaux"
  exclude-result-prefixes="tei dts xs edt cartu chr"
>
  <!-- Feuille en blocs : 0. déclarations ; 1. historique ÉLEC ; 2. blocs hteiml génériques ; 3. propre au projet ;
       4. mécanismes communs (liens vers les anciens sites). Modules communs importés : tableau filtrable, bibliographie. -->

  <!-- ==== 0. DÉCLARATIONS : imports, modules, paramètres, sortie ==== -->

  <xsl:import href="../../renderers/hteiml/xsl/tei2html.xsl"/>
  <!-- Module commun de bibliographie (listBibl). La page de titre est servie à part (teiHeader2html.xsl). -->
  <xsl:import href="bibliographie.xsl"/>
  <!-- Identifiant de la ressource servie : sert aux liens du tableau des actes vers la page de chaque acte. -->
  <!-- Par défaut, lu sur les identifiants du document servi, qui commencent tous par le code de la ressource. -->
  <!-- Tomes fusionnés (MAUB-AB, NDPA-EG, SCCO-AB, SMPA-AB) : « SMPA-AB-01_0001 » donne « SMPA-AB ». -->
  <xsl:param name="resource" select="(for $i in (//@xml:id)[matches(., '^[A-Z]{4,5}-[A-Z]{2}(-\d+)?_')][1] return replace($i, '^([A-Z]{4,5}-[A-Z]{2})(-\d+)?_.*$', '$1'), '')[1]"/>
  <!-- Préfixe des liens internes ; la copie servie en local le remplace par '/cartulaires/document/'. -->
  <!-- Liens relatifs (« HDPAR-HD?refId=… ») : dots-vue les résout depuis /<projet>/document/<ressource>. -->
  <xsl:variable name="document-base" select="''"/>
  <xsl:output indent="no"/><!-- Sans cela, dots-vue colle les mots (condense). -->
  <!-- Chapitres et pages du Cartulaire blanc, pages de l'Inventaire général et du site de Saint-Denis :
       rendus par cartulaires-saint-denis.xsl, repérés à leur premier identifiant. -->
  <xsl:variable name="cartu-sd" as="xs:boolean"
    select="matches(string((//@xml:id)[1]), '^((beaurain|dugny|pierrefitte|rueil|saint-martin|tremblay|ully|cartulaire-blanc|inventaire|saint-denis-site|actes-haut-moyen-age)(-|$)|sd-)')"/>
  <xsl:template match="document-node()[$cartu-sd]" priority="1000">
    <xsl:sequence select="transform(map {
        'stylesheet-location': resolve-uri('cartulaires-saint-denis.xsl', static-base-uri()),
        'source-node': .,
        'stylesheet-params': map { QName('', 'static_path'): $static_path } })?output"/>
  </xsl:template>
  <!-- Inventaire général des chartes de Saint-Denis (ISD-vol1-3) : rendu par cartulaires-inventaire.xsl,
       repéré à son premier identifiant (« ISD-vol1 », « ISD-vol2_notice1182 »). -->
  <xsl:variable name="cartu-isd" as="xs:boolean" select="starts-with(string((//@xml:id)[1]), 'ISD-vol')"/>
  <xsl:template match="document-node()[$cartu-isd]" priority="1001">
    <xsl:sequence select="transform(map {
        'stylesheet-location': resolve-uri('cartulaires-inventaire.xsl', static-base-uri()),
        'source-node': .,
        'stylesheet-params': map { QName('', 'static_path'): $static_path } })?output"/>
  </xsl:template>
  <!-- ==== 1. HISTORIQUE : feuille de l'ÉLEC ==== -->

  <xsl:template match="tei:unclear[not(node())]" priority="5">
    <span class="unclear" title="lecture incertaine">[?]</span>
  </xsl:template>
  <!-- ne pas sortir le back qui ne doit contenir que des index -->
  <xsl:template match="/tei:TEI/tei:text/tei:back"/>

  <xsl:template match="//tei:front/tei:div[@type='dissertation']">
    <section class="div dissertation level2">
      <h3>Dissertation critique</h3><xsl:apply-templates/>
    </section>
  </xsl:template>

  <!-- ==== 2. BLOCS HTEIML GÉNÉRIQUES : enveloppe dts:wrapper et notes, numérotation des notes, noms ==== -->
  <!-- Appel d'une note d'apparat (note à lettre) : classe app-ref en plus du rendu de hteiml. -->
  <!-- Note identique à une note précédente de même numéro dans le même acte : pas répétée en pied de page,
       son appel renvoie à la première. -->
  <xsl:function name="cartu:note-premiere" as="element()?" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:param name="n" as="element()"/>
    <xsl:sequence select="($n/preceding::tei:note[@n = $n/@n][@xml:id][normalize-space(.) = normalize-space($n)][let $a := ancestor::tei:text[1], $b := $n/ancestor::tei:text[1] return (empty($a) and empty($b)) or ($a is $b)])[1]"/>  <!-- le pied de page travaille sur une copie des notes, sans acte parent -->
  </xsl:function>
  <xsl:template match="tei:note[@n][exists(cartu:note-premiere(.))]" mode="fn" priority="40" xmlns:cartu="urn:cartu"/>

  <xsl:template match="tei:note" priority="40" version="3.0">
    <xsl:variable name="n"><xsl:call-template name="note-n"/></xsl:variable>
    <xsl:variable name="lettre" select="matches(normalize-space($n), '^[a-z]+$')"/>
    <xsl:variable name="premiere" select="if (@n) then cartu:note-premiere(.) else ()" xmlns:cartu="urn:cartu"/>
    <xsl:choose>
      <xsl:when test="$lettre or exists($premiere)">
        <xsl:variable name="rendu"><xsl:next-match/></xsl:variable>
        <xsl:apply-templates select="$rendu/node()" mode="cartu-app-ref">
          <xsl:with-param name="lettre" select="$lettre" tunnel="yes"/>
          <xsl:with-param name="cible" select="string($premiere/@xml:id)" tunnel="yes"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise><xsl:next-match/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="@* | node()" mode="cartu-app-ref">
    <xsl:copy><xsl:apply-templates select="@* | node()" mode="cartu-app-ref"/></xsl:copy>
  </xsl:template>
  <xsl:template match="*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteref']/@href" mode="cartu-app-ref">
    <xsl:param name="cible" tunnel="yes" select="''"/>
    <xsl:attribute name="href" select="if ($cible != '') then concat('#', $cible) else ."/>
  </xsl:template>
  <xsl:template match="*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteref']/@class" mode="cartu-app-ref">
    <xsl:param name="lettre" tunnel="yes" select="false()"/>
    <xsl:attribute name="class" select="if ($lettre) then concat(., ' app-ref') else ."/>
  </xsl:template>

  <!-- Blanc avec retour à la ligne entre deux éléments en ligne : rendu en espace simple, que dots-vue (condense)
       garde. Pas devant une note : l'appel reste collé au mot. -->
  <xsl:template match="text()[not(normalize-space())][contains(., '&#10;')][preceding-sibling::*][following-sibling::*[1][not(self::tei:note)]][../text()[normalize-space()]]" priority="2">
    <xsl:text> </xsl:text>
  </xsl:template>

  <!-- Blanc entre un appel de note et la ponctuation qui suit (cartu:blanc-apres-note). -->
  <xsl:template match="text()[preceding-sibling::node()[1][self::tei:note]][matches(., '^[ \t\r\n]+[;:?!»,.)\]]')]" priority="6" version="3.0">
    <xsl:value-of select="cartu:blanc-apres-note(string(.))"/>
  </xsl:template>

  <!-- Cartes de situation des notices : un <p> qui ne contient qu'une <graphic> devient une figure, légende = <desc> ;
       pour Cassini, le lien Géoportail du <p><ref> précédent passe sur la légende. -->
  <xsl:template match="tei:p[not(text()[normalize-space()])][count(*) = 1][tei:graphic[starts-with(@url, '/images/cartulaires/')]]" priority="10">
    <xsl:variable name="g" select="tei:graphic"/>
    <xsl:variable name="desc" select="normalize-space($g/tei:desc)"/>
    <xsl:variable name="lien" select="preceding-sibling::*[1][self::tei:p][not(text()[normalize-space()])][count(*) = 1]/tei:ref/@target[contains($g/@url, '-cassini.png')]"/>
    <figure class="cartu-carte">
      <img src="{$g/@url}" alt="{$desc}" loading="lazy"/>
      <xsl:if test="$desc != ''">
        <figcaption>
          <xsl:choose>
            <xsl:when test="$lien"><a href="{$lien}" target="_blank" rel="noopener"><xsl:value-of select="$desc"/></a></xsl:when>
            <xsl:otherwise><xsl:value-of select="$desc"/></xsl:otherwise>
          </xsl:choose>
        </figcaption>
      </xsl:if>
    </figure>
  </xsl:template>
  <xsl:template match="tei:p[not(text()[normalize-space()])][count(*) = 1][tei:ref]
                            [following-sibling::*[1][self::tei:p][not(text()[normalize-space()])][count(*) = 1]/tei:graphic[contains(@url, '-cassini.png')]]" priority="10"/>


  <!-- Fragment sans tei:text (index, parties) servi dans un dts:wrapper : bloc de notes de hteiml ajouté,
       sans le classement par page. -->
  <!-- Pas de second bloc si le rendu en contient déjà un ; le lien de retour de la note vise l'id de l'appel. -->
  <!-- Conteneur dts:wrapper traversé ici ; les pages sans <text> (index, parties) ont leur propre modèle, ci-dessous. -->
  <!-- Pied de page en deux sections : l'apparat (notes à lettre) dans p.apparatus, puis les notes numérotées,
       renumérotées 1 à n dans l'ordre de leur premier appel ; les notes sans appel viennent à la fin. -->
  <xsl:template match="*[local-name() = 'wrapper'][.//tei:note]" priority="30" version="3.0">
    <xsl:variable name="rendu"><xsl:next-match/></xsl:variable>
    <xsl:variable name="en-place" select="$rendu//*[local-name() = 'p'][tokenize(@class, '\s+') = 'note-place']/@data-note/string()"/>
    <xsl:variable name="notes" select="$rendu//*[local-name() = 'section'][tokenize(@class, '\s+') = 'footnotes']//*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note'][@id][not(@id = $en-place)]"/>
    <xsl:variable name="numerotees" select="$notes[not(cartu:pied-lettre(.))]/string(@id)"/>
    <xsl:variable name="appels" select="distinct-values($rendu//*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteref']/substring-after(@href, '#'))"/>
    <xsl:variable name="ordre" select="($appels[. = $numerotees], $numerotees[not(. = $appels)])"/>
    <!-- lettres d'apparat : relettrées a, b, c… dans l'ordre des appels seulement si une même lettre revient -->
    <xsl:variable name="lettrees" select="($notes[cartu:pied-lettre(.)], $rendu//*[local-name() = 'p'][tokenize(@class, '\s+') = 'apparatus']/*[local-name() = 'span'][tokenize(@class, '\s+') = 'note'][@id])"/>
    <!-- note d'apparat sans appel, identique à une note appelée (même lettre, même texte) : retirée -->
    <xsl:variable name="lettres-doublons" select="$lettrees[not(@id = $appels)][normalize-space(.) = $lettrees[@id = $appels]/normalize-space(.)]/string(@id)"/>
    <xsl:variable name="ids-lettres" select="$lettrees[not(@id = $lettres-doublons)]/string(@id)"/>
    <xsl:variable name="ordre-lettres" select="if (count(distinct-values($lettrees[@id = $ids-lettres]/replace(normalize-space((.//*[local-name() = 'a'])[1]), '\.$', ''))) lt count($ids-lettres)) then ($appels[. = $ids-lettres], $ids-lettres[not(. = $appels)]) else ()"/>
    <!-- une seule section de notes, la dernière : hteiml en ouvre une autre pour une note sans appel de
         l'en-tête de l'acte, qui sortait avant les autres (NDVC-AB_0003) -->
    <xsl:variable name="sections" select="$rendu//*[local-name() = 'section'][tokenize(@class, '\s+') = 'footnotes']"/>
    <xsl:apply-templates select="$rendu/node()" mode="cartu-pied">
      <xsl:with-param name="ordre" select="$ordre" tunnel="yes"/>
      <xsl:with-param name="ordre-lettres" select="$ordre-lettres" tunnel="yes"/>
      <xsl:with-param name="lettres-doublons" select="$lettres-doublons" tunnel="yes"/>
      <xsl:with-param name="sections" select="$sections" tunnel="yes"/>
      <xsl:with-param name="en-place" select="$en-place" tunnel="yes"/>
      <xsl:with-param name="ids-appels" select="$rendu//*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteref']/string(@id)" tunnel="yes"/>
    </xsl:apply-templates>
  </xsl:template>
  <xsl:function name="cartu:pied-lettre" as="xs:boolean" version="3.0">
    <xsl:param name="note" as="element()"/>
    <xsl:sequence select="matches(normalize-space(($note//*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteback'])[1]), '^[a-z]+\.?$')"/>
  </xsl:function>
  <!-- Retour d'une note à son appel : l'adresse du TEI si un appel la porte, sinon l'appel « id de la note_ ». -->
  <xsl:function name="cartu:retour" as="xs:string" version="3.0">
    <xsl:param name="href" as="xs:string"/>
    <xsl:param name="id" as="xs:string"/>
    <xsl:param name="ids-appels" as="xs:string*"/>
    <xsl:sequence select="if (not(substring-after($href, '#') = $ids-appels) and concat($id, '_') = $ids-appels) then concat('#', $id, '_') else $href"/>
  </xsl:function>
  <!-- rang → lettre : 1 → a … 26 → z, 27 → aa -->
  <xsl:function name="cartu:lettre" as="xs:string" version="3.0">
    <xsl:param name="rang" as="xs:integer"/>
    <xsl:sequence select="if ($rang le 26) then codepoints-to-string(96 + $rang) else concat(codepoints-to-string(96 + ($rang - 1) idiv 26), codepoints-to-string(97 + ($rang - 1) mod 26))"/>
  </xsl:function>
  <xsl:template match="@* | node()" mode="cartu-pied">
    <xsl:copy><xsl:apply-templates select="@* | node()" mode="cartu-pied"/></xsl:copy>
  </xsl:template>
  <!-- appel d'une note numérotée : nouveau numéro -->
  <xsl:template match="*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteref']" mode="cartu-pied" version="3.0">
    <xsl:param name="ordre" tunnel="yes" as="xs:string*"/>
    <xsl:param name="ordre-lettres" tunnel="yes" as="xs:string*"/>
    <xsl:variable name="rang" select="index-of($ordre, substring-after(@href, '#'))[1]"/>
    <xsl:variable name="rang-lettre" select="index-of($ordre-lettres, substring-after(@href, '#'))[1]"/>
    <xsl:choose>
      <xsl:when test="exists($rang)">
        <xsl:copy>
          <xsl:copy-of select="@*"/>
          <sup><xsl:value-of select="$rang"/></sup>
        </xsl:copy>
      </xsl:when>
      <xsl:when test="exists($rang-lettre)">
        <xsl:copy>
          <xsl:copy-of select="@*"/>
          <sup><xsl:value-of select="cartu:lettre($rang-lettre)"/></sup>
        </xsl:copy>
      </xsl:when>
      <xsl:otherwise><xsl:next-match/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="*[local-name() = 'section'][tokenize(@class, '\s+') = 'footnotes']" mode="cartu-pied" version="3.0">
    <xsl:param name="ordre" tunnel="yes" as="xs:string*"/>
    <xsl:param name="ordre-lettres" tunnel="yes" as="xs:string*"/>
    <xsl:param name="sections" tunnel="yes" as="element()*"/>
    <xsl:param name="en-place" tunnel="yes" as="xs:string*"/>
    <xsl:param name="ids-appels" tunnel="yes" as="xs:string*"/>
    <xsl:variable name="tout" select="$sections//*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note'][@id]"/>
    <xsl:variable name="notes" select="$tout[not(@id = $en-place)]"/>
    <xsl:variable name="apparat" select="$notes[cartu:pied-lettre(.)]"/>
    <xsl:variable name="micy" select="$sections/*[local-name() = 'p'][tokenize(@class, '\s+') = 'apparatus']"/>
    <xsl:if test=". is $sections[last()] and (exists($notes) or exists($micy))">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <!-- ce qui n'est ni note, ni intertitre de page, ni apparat (rare) est gardé en tête -->
      <xsl:apply-templates select="$sections/node()[not(self::*[local-name() = 'div'][tokenize(@class, '\s+') = 'page'])][not(. intersect ($tout, $micy))]" mode="cartu-pied"/>
      <xsl:if test="exists($apparat) or exists($micy)">
        <p class="apparatus">
          <xsl:apply-templates select="$micy/node()" mode="cartu-pied"/>
          <xsl:for-each select="$apparat">
            <xsl:variable name="retour" select="(.//*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteback'])[1]"/>
            <xsl:variable name="rang-lettre" select="index-of($ordre-lettres, string(@id))[1]"/>
            <span class="note" id="{@id}">
              <a class="" href="{cartu:retour(string($retour/@href), string(@id), $ids-appels)}"><xsl:value-of select="if (exists($rang-lettre)) then cartu:lettre($rang-lettre) else replace(normalize-space($retour), '\.$', '')"/></a>
              <xsl:text> </xsl:text>
              <xsl:for-each select="node()[not(. is $retour)]">
                <xsl:choose>
                  <!-- note d'apparat en paragraphes : le contenu, sans le <p> (pas de bloc dans un span) -->
                  <xsl:when test="self::*[local-name() = 'p']">
                    <xsl:apply-templates select="node()[not(. is $retour)]" mode="cartu-pied"/>
                    <xsl:text> </xsl:text>
                  </xsl:when>
                  <xsl:otherwise><xsl:apply-templates select="." mode="cartu-pied"/></xsl:otherwise>
                </xsl:choose>
              </xsl:for-each>
            </span>
            <xsl:text> </xsl:text>
          </xsl:for-each>
        </p>
      </xsl:if>
      <xsl:for-each select="$notes[not(cartu:pied-lettre(.))]">
        <xsl:sort select="(index-of($ordre, string(@id)), 9999)[1]" data-type="number"/>
        <xsl:apply-templates select="." mode="cartu-pied"/>
      </xsl:for-each>
    </xsl:copy>
    </xsl:if>
  </xsl:template>
  <xsl:template match="*[local-name() = 'p'][tokenize(@class, '\s+') = 'apparatus']/*[local-name() = 'span'][tokenize(@class, '\s+') = 'note'][@id]" mode="cartu-pied" version="3.0">
    <xsl:param name="lettres-doublons" tunnel="yes" as="xs:string*"/>
    <xsl:if test="not(@id = $lettres-doublons)"><xsl:next-match/></xsl:if>
  </xsl:template>
  <!-- lettre affichée dans une note d'apparat déjà rangée dans p.apparatus -->
  <xsl:template match="*[local-name() = 'p'][tokenize(@class, '\s+') = 'apparatus']/*[local-name() = 'span'][tokenize(@class, '\s+') = 'note'][@id]/*[local-name() = 'a'][1]" mode="cartu-pied" version="3.0">
    <xsl:param name="ordre-lettres" tunnel="yes" as="xs:string*"/>
    <xsl:variable name="rang-lettre" select="index-of($ordre-lettres, string(../@id))[1]"/>
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:value-of select="if (exists($rang-lettre)) then cartu:lettre($rang-lettre) else string(.)"/>
    </xsl:copy>
  </xsl:template>
  <!-- numéro affiché dans la note -->
  <xsl:template match="*[local-name() = 'a'][tokenize(@class, '\s+') = 'noteback']" mode="cartu-pied" version="3.0">
    <xsl:param name="ordre" tunnel="yes" as="xs:string*"/>
    <xsl:param name="ids-appels" tunnel="yes" as="xs:string*"/>
    <xsl:variable name="id" select="string(ancestor::*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note'][@id][1]/@id)"/>
    <xsl:variable name="rang" select="index-of($ordre, $id)[1]"/>
    <xsl:copy>
      <xsl:copy-of select="@* except @href"/>
      <!-- note de renvoi, sans appel par nature : numéro sans lien -->
      <xsl:if test="not(ancestor::*[tokenize(@class, '\s+') = 'renvoi']) or concat($id, '_') = $ids-appels">
        <xsl:attribute name="href" select="cartu:retour(string(@href), $id, $ids-appels)"/>
      </xsl:if>
      <xsl:value-of select="if (exists($rang)) then concat($rang, '. ') else string(.)"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="*[local-name() = 'wrapper']" priority="5" version="3.0">
    <!-- Notes répétées (voir « Note répétée », bloc 3) retirées du pied de page. -->
    <xsl:variable name="doublons" select="for $n in .//tei:note[@n][@xml:id] return (if (exists(cartu:note-premiere($n))) then string($n/@xml:id) else ())" xmlns:cartu="urn:cartu"/>
    <xsl:choose>
      <xsl:when test="not(.//tei:note)"><xsl:apply-templates/></xsl:when>
      <xsl:otherwise>
        <xsl:variable name="rendu"><xsl:apply-templates/></xsl:variable>
        <!-- et toute note rendue deux fois sous le même identifiant (hteiml : avant le premier saut de
             page et sur sa page, NDVC-AB_0712) -->
        <xsl:variable name="ids" select="$rendu//*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note']/@id/string()"/>
        <xsl:choose>
          <xsl:when test="empty($doublons) and count($ids) = count(distinct-values($ids))"><xsl:sequence select="$rendu/node()"/></xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="$rendu/node()" mode="cartu-sans-doublon">
              <xsl:with-param name="doublons" select="$doublons" tunnel="yes"/>
            </xsl:apply-templates>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="@* | node()" mode="cartu-sans-doublon">
    <xsl:copy><xsl:apply-templates select="@* | node()" mode="cartu-sans-doublon"/></xsl:copy>
  </xsl:template>
  <xsl:template match="*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note'][@id]" mode="cartu-sans-doublon">
    <xsl:param name="doublons" tunnel="yes" as="xs:string*"/>
    <xsl:variable name="id" select="string(@id)"/>
    <xsl:if test="not($id = $doublons) and not(preceding::*[local-name() = ('aside', 'div')][tokenize(@class, '\s+') = 'note'][@id = $id])"><xsl:next-match/></xsl:if>
  </xsl:template>
  <xsl:template match="*[local-name() = 'wrapper'][not(.//tei:text)]" priority="20">
    <!-- apply-templates et non apply-imports : le hteiml du serveur n'a pas de règle pour dts:wrapper. -->
    <xsl:variable name="rendu">
      <xsl:apply-templates/>
    </xsl:variable>
    <xsl:copy-of select="$rendu"/>
    <xsl:if test="not($rendu//*[@class = 'footnotes'])">
      <xsl:variable name="notes-cont" select="."/>
      <xsl:variable name="notes">
        <xsl:for-each select="/">
          <xsl:call-template name="footnotes">
            <xsl:with-param name="cont" select="$notes-cont"/>
            <xsl:with-param name="pb" select="/.."/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:variable>
      <xsl:apply-templates select="$notes/node()" mode="cartu-notes"/>
    </xsl:if>
  </xsl:template>
  <xsl:template match="*" mode="cartu-notes">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates mode="cartu-notes"/>
    </xsl:copy>
  </xsl:template>
  <xsl:template match="*[local-name() = 'a'][@class = 'noteback'][ancestor::*[@id][contains(@class, 'note')]]" mode="cartu-notes">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:attribute name="href" select="concat('#', ancestor::*[@id][contains(@class, 'note')][1]/@id, '_')"/>
      <xsl:apply-templates mode="cartu-notes"/>
    </xsl:copy>
  </xsl:template>
  <!-- Note sans numéro placée dans le front, hors du texte : rendue à sa place, en paragraphe. -->
  <xsl:template match="tei:note[(not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) )]" priority="45">
    <p class="note-tradition"><xsl:apply-templates select="if (count(*) = 1 and tei:p and normalize-space(string-join(text(), '')) = '') then tei:p/node() else node()"/></p>
  </xsl:template>
  <!-- Note sans appel, enfant d'une div du corps (« (Signa) », « (Monogramme) ») : rendue à sa place en petit paragraphe ;
       data-note porte l'id que hteiml lui donnerait en pied de page, pour l'en retirer. -->
  <xsl:template match="tei:note[not(@*)][parent::tei:div or parent::tei:body][ancestor::tei:body]" priority="45">
    <xsl:variable name="id"><xsl:call-template name="id"/></xsl:variable>
    <p class="note-place" data-note="{$id}"><xsl:apply-templates select="if (count(*) = 1 and tei:p and normalize-space(string-join(text(), '')) = '') then tei:p/node() else node()"/></p>
  </xsl:template>
  <!-- Notes du censier de SMPA-EG encodées en <p type="note"> : rendues comme des notes (petites, sous un filet). -->
  <xsl:template match="tei:p[@type = 'note']" priority="35">
    <p class="cartu-note-censier{if (preceding-sibling::*[1][self::tei:p[@type = 'note']]) then '' else ' premiere'}"><xsl:apply-templates/></p>
  </xsl:template>
  <!-- Titres des sections d'un censier en texte continu, deux niveaux : petites capitales (rend="sc"), italique (rend="i").
       La section garde l'identifiant de l'article (renvois des index). -->
  <xsl:template match="tei:div[@type = 'section'][ancestor::tei:group[contains(@xml:id, 'censier')]]/tei:head" priority="50" version="3.0">
    <xsl:element name="{if (@rend = 'sc') then 'h3' else 'h4'}" namespace="http://www.w3.org/1999/xhtml">
      <xsl:attribute name="class" select="concat('censier-titre censier-niveau-', if (@rend = 'sc') then '1' else '2')"/>
      <xsl:attribute name="id" select="concat('ct-', generate-id(.))"/>
      <xsl:apply-templates/>
    </xsl:element>
  </xsl:template>
  <!-- Corpus sigillorum (annexes de SAPC-AB) : une classe par sorte de ligne (sigillant, lieu, date et cote, description). -->
  <xsl:template version="3.0" priority="35" match="tei:div[tei:head[matches(normalize-space(.), 'Corpus sigillorum', 'i')]]/tei:div//tei:p">
    <xsl:variable name="s" select="normalize-space(string-join(.//text()[not(ancestor::tei:note)], ''))"/>
    <xsl:variable name="sorte" select="if (*[1][self::tei:hi[@rend = 'b']] and normalize-space(string-join(text()[. &lt;&lt; current()/*[1]], '')) = '') then 'sceau-sigillant'
      else if (matches($s, '^[–-]\s')) then 'sceau-lieu'
      else if (matches($s, '^(\d+\s*[-–]\s*)?\d{4}')) then 'sceau-cote'
      else 'sceau-description'"/>
    <p class="p {$sorte}"><xsl:apply-templates/></p>
  </xsl:template>
  <!-- Apparat de SMMI-AB : les notes <note type="n1"> vont dans <p class="apparatus"> en tête des notes.
       Copie du modèle nommé « footnotes » de tei2html.xsl ; sans note n1, résultat identique à hteiml. -->
  <xsl:template match="tei:note[@type = 'n1' or (string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))) or (not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) )]" mode="fn" priority="25"/>
  <xsl:template name="footnotes" xmlns:epub="http://www.idpf.org/2007/ops">
    <xsl:param name="cont" select="*"/>
    <xsl:param name="pb" select="$cont//tei:pb[@n][not(@ed)]"/>
    <xsl:variable name="notes">
      <xsl:variable name="apparatus">
        <xsl:for-each select="$cont//(tei:app | tei:note[@type = 'n1' or matches(normalize-space(@n), '^[a-z]+$')])">
          <xsl:choose>
            <!-- Variante de Micy : la lettre, puis le texte (sans la virgule de note-inline). -->
            <xsl:when test="self::tei:note[@type = 'n1' or matches(normalize-space(@n), '^[a-z]+$')]">
              <xsl:variable name="id"><xsl:call-template name="id"/></xsl:variable>
              <span class="note" id="{$id}"><a class="" href="#{$id}_"><xsl:call-template name="note-n"/></a><xsl:text> </xsl:text><xsl:apply-templates select="if (count(*) = 1 and tei:p and normalize-space(string-join(text(), '')) = '') then tei:p/node() else node()"/></span>
              <xsl:text> </xsl:text>
            </xsl:when>
            <xsl:otherwise><xsl:call-template name="note-inline"/></xsl:otherwise>
          </xsl:choose>
        </xsl:for-each>
      </xsl:variable>
      <xsl:if test="$apparatus != ''">
        <p class="apparatus">
          <xsl:copy-of select="$apparatus"/>
        </p>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="$pb">
          <xsl:variable name="notes1" select="key('note-pb', '')[not(@type = 'n1' or (string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))) or (not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) ))][not(cartu:lettre-cachee(.))]"/>
          <xsl:if test="$notes1">
            <div class="page">
              <xsl:for-each select="$notes1[@resp = 'author'][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
              <xsl:for-each select="$notes1[@resp = 'editor'][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
              <xsl:for-each select="$notes1[not(@resp) or (@resp != 'editor' and @resp != 'author')][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
            </div>
          </xsl:if>
          <xsl:for-each select="$pb">
            <xsl:variable name="notes4page">
              <xsl:for-each select="key('note-pb', generate-id())[not(@type = 'n1' or (string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))) or (not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) ))][not(cartu:lettre-cachee(.))][@resp = 'author'][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
              <xsl:for-each select="key('note-pb', generate-id())[not(@type = 'n1' or (string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))) or (not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) ))][not(cartu:lettre-cachee(.))][@resp = 'editor'][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
              <xsl:for-each select="key('note-pb', generate-id())[not(@type = 'n1' or (string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))) or (not(@n) and not(@type) and (parent::tei:front or parent::tei:div[ancestor::tei:front]) ))][not(cartu:lettre-cachee(.))][not(@resp) or (@resp != 'editor' and @resp != 'author')][not(@place = 'margin')]">
                <xsl:call-template name="note"/>
              </xsl:for-each>
            </xsl:variable>
            <xsl:if test="$notes4page != ''">
              <div class="page">
                <div class="b note-page">
                  <xsl:call-template name="a"/>
                </div>
                <xsl:copy-of select="$notes4page"/>
              </div>
            </xsl:if>
          </xsl:for-each>
        </xsl:when>
        <xsl:when test="$cont">
          <xsl:apply-templates select="$cont" mode="fn">
            <xsl:with-param name="resp">author</xsl:with-param>
          </xsl:apply-templates>
          <xsl:apply-templates select="$cont" mode="fn">
            <xsl:with-param name="resp">editor</xsl:with-param>
          </xsl:apply-templates>
          <xsl:apply-templates select="$cont" mode="fn"/>
        </xsl:when>
        <xsl:when test="key('id', 'note-footseq')">
          <xsl:apply-templates select="*" mode="fn"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates select="*" mode="fn">
            <xsl:with-param name="resp">author</xsl:with-param>
          </xsl:apply-templates>
          <xsl:apply-templates select="*" mode="fn">
            <xsl:with-param name="resp">editor</xsl:with-param>
          </xsl:apply-templates>
          <xsl:apply-templates select="*" mode="fn"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:if test="$notes != ''">
      <xsl:variable name="el">
        <xsl:choose>
          <xsl:when test="$format = $epub2">div</xsl:when>
          <xsl:otherwise>section</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:element name="{$el}" namespace="http://www.w3.org/1999/xhtml">
        <xsl:attribute name="class">footnotes</xsl:attribute>
        <xsl:if test="$format = $epub3">
          <xsl:attribute name="epub:type">footnotes</xsl:attribute>
        </xsl:if>
        <xsl:copy-of select="$notes"/>
      </xsl:element>
    </xsl:if>
  </xsl:template>

  <!-- Le modèle *[tei:surname] de teiHeader2html.xsl, sans mode, perd le texte propre à l'élément dans le corps du texte
       (« Berman (Constance H.) ») : corrigé ici pour ce corpus. -->
  <xsl:template priority="8"
      match="tei:persName[tei:surname] | tei:name[tei:surname]
           | tei:placeName[tei:surname] | tei:orgName[tei:surname]
           | tei:author[tei:surname] | tei:editor[tei:surname]">
    <!-- author et editor : la référence est rendue par hteiml, via le module commun des bibliographies. -->
    <span class="{local-name()}"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- ==== 3. PROPRE AU PROJET ==== -->

  <!-- Intertitre de page des notes en notation tome + page (« 3_0102 ») : « t. III, p. 102 ». -->
  <xsl:template match="tei:pb[matches(normalize-space(@n), '^(t?\d+_p?\d+|[IVX]+\.\s*\d+)$')]" mode="a" priority="5" version="3.0">
    <a>
      <xsl:attribute name="href"><xsl:call-template name="href"/></xsl:attribute>
      <xsl:value-of select="edt:page-libelle(edt:tome-page(normalize-space(@n)))"/>
    </a>
  </xsl:template>

  <!-- En-tête d'acte : un <head> qui ne fait que répéter le numéro de l'acte n'est pas répété. -->
  <xsl:template match="tei:text[@n]/tei:front/tei:head[replace(normalize-space(.), '[\s.]', '') = replace(normalize-space(../../@n), '[\s.]', '')]" priority="16" version="3.0"/>
  <!-- Date d'acte : une virgule entre lieu et date qui se suivent sans ponctuation ; une ponctuation présente est gardée. -->
  <xsl:template priority="16" version="3.0" match="tei:front/tei:docDate/*[self::tei:date or self::tei:placeName or self::tei:name]
      [following-sibling::*[1][self::tei:date or self::tei:placeName or self::tei:name]]
      [not(following-sibling::node()[1][self::text()][normalize-space()])]">
    <xsl:next-match/>
    <!-- « 21 avril. Paris » : déjà ponctué, une espace seulement -->
    <xsl:if test="not(matches(normalize-space(.), '[.,;:]$'))"><xsl:text>,</xsl:text></xsl:if>
    <xsl:text> </xsl:text>
  </xsl:template>

  <!-- Bloc de présentation ou signature vide : rien (la page garde le sommaire de ses sous-parties) ;
       de même pour un <head/> vide, sauf s'il porte un élément (<pb/>). -->
  <xsl:template match="tei:front/tei:argument[not(normalize-space())] | tei:front/tei:byline[not(normalize-space())]
      | tei:front/tei:head[not(normalize-space())][not(*)]" priority="16"/>

  <!-- Bibliographies non encodées en listBibl (listes d'items avec <bibl>, paragraphes en forme de référence
       dans une page de bibliographie) : passées au module commun ; le listBibl est fabriqué à la volée. -->
  <xsl:function name="cartu:page-biblio" as="xs:boolean" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:param name="d" as="element()?"/>
    <xsl:sequence select="exists($d/tei:head[matches(normalize-space(.), 'bibliograph|sources imprim', 'i')]) and empty($d//tei:listBibl)"/>
  </xsl:function>
  <xsl:function name="cartu:p-reference" as="xs:boolean" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:param name="p" as="element()"/>
    <xsl:variable name="t" select="normalize-space($p)"/>
    <xsl:sequence select="matches($t, '^([A-ZÉÈ][\w’''\-]+( [A-ZÉ][\w’''\-]+)? \(|[A-ZÉ]{3,}|[A-ZÉ][a-zé]+ [A-ZÉ][\w’''\-]+,|[A-Z]\.(-[A-Z]\.)? [A-ZÉ]{2,})')
                          or exists($p/node()[self::* or normalize-space()][1][self::tei:hi[@rend = ('i', 'italic')]])"/>
  </xsl:function>
  <xsl:template match="tei:list[tei:item][every $i in tei:item satisfies exists($i/tei:bibl)]" priority="15" version="3.0">
    <xsl:variable name="lb"><tei:listBibl><xsl:copy-of select="tei:item/tei:bibl"/></tei:listBibl></xsl:variable>
    <xsl:apply-templates select="$lb/tei:listBibl"/>
  </xsl:template>
  <xsl:template match="tei:p[cartu:page-biblio(..)][cartu:p-reference(.)]" priority="15" version="3.0" xmlns:cartu="urn:cartu">
    <!-- première référence d'une suite : toute la suite en une liste ; les suivantes sont déjà rendues -->
    <xsl:if test="not(preceding-sibling::*[not(self::tei:pb)][1][self::tei:p][cartu:p-reference(.)])">
      <xsl:variable name="fin" select="following-sibling::*[not(self::tei:pb)][not(self::tei:p and cartu:p-reference(.))][1]"/>
      <xsl:variable name="run" select="(., following-sibling::tei:p[cartu:p-reference(.)][empty($fin) or . &lt;&lt; $fin])"/>
      <xsl:variable name="lb"><tei:listBibl><xsl:for-each select="$run"><tei:bibl><xsl:copy-of select="node()"/></tei:bibl></xsl:for-each></tei:listBibl></xsl:variable>
      <xsl:apply-templates select="$lb/tei:listBibl"/>
    </xsl:if>
  </xsl:template>

  <!-- Entrée d'index : vedette et numéros d'actes, puis la description (div.desc de hteiml).
       En excludeFragments=true, les <item> sont enfants directs du dts:wrapper. -->
  <xsl:template match="tei:item[parent::tei:list[@type = 'index'] or parent::*[local-name() = 'wrapper']]/tei:desc" priority="20">
    <!-- La description s'affiche à sa place, sous la ligne de l'entrée. -->
    <div class="cartu-desc"><xsl:apply-imports/></div>
  </xsl:template>
  <!-- Sauts de page tombant dans une entrée d'index : remontés en tête de l'entrée ; le blanc laissé avant la ponctuation est retiré. -->
  <!-- Toute entrée d'index ou sous-entrée : repères de page en tête, puis le contenu. -->
  <xsl:template match="tei:item[parent::tei:list[@type = 'index'] or parent::*[local-name() = 'wrapper'] or parent::tei:list[@type = ('-', 'o', '1')][ancestor::tei:item]]" priority="20" version="3.0">
    <li>
      <xsl:call-template name="atts"/>
      <!-- Saut de page entre deux entrées : rattaché à l'entrée qui suit. -->
      <xsl:variable name="pb-avant" select="preceding-sibling::tei:pb[following-sibling::tei:item[1] is current()]"/>
      <xsl:apply-templates select="$pb-avant | .//tei:pb">
        <xsl:with-param name="pb-en-tete" tunnel="yes" select="true()"/>
      </xsl:apply-templates>
      <!-- Repères de page sans image Gallica : une seule étiquette (« p. 823 », « p. 614–622 »), placée dans la marge par la CSS. -->
      <!-- Vignettes pour Gallica seulement ; ailleurs, l'étiquette mène à l'image du premier repère s'il en a une. -->
      <xsl:variable name="pbs" select="($pb-avant | .//tei:pb)[not(contains(@facs, 'gallica.bnf.fr'))][normalize-space(@n)]"/>
      <xsl:variable name="pages" select="$pbs/normalize-space(@n)"/>
      <xsl:if test="exists($pages)">
        <xsl:variable name="etiquette" select="concat('p.&#160;', $pages[1], if (count($pages) > 1) then concat('–', $pages[last()]) else '')"/>
        <xsl:choose>
          <xsl:when test="starts-with($pbs[1]/@facs, 'http')">
            <a class="cartu-pb-marge" href="{$pbs[1]/@facs}" target="_blank" rel="noopener" title="Page de l’index imprimé">
              <xsl:value-of select="$etiquette"/>
            </a>
          </xsl:when>
          <xsl:otherwise><span class="cartu-pb-marge"><xsl:value-of select="$etiquette"/></span></xsl:otherwise>
        </xsl:choose>
      </xsl:if>
      <xsl:apply-templates/>
    </li>
  </xsl:template>
  <!-- Index sur une seule page : lettres repliables, entrées en lignes avec les numéros d'actes. -->
  <!-- Renvois « voir » : ressources dont les lettres sont des unités citables sous une unité index-complet. -->
  <!-- Lettre d'index qui est une unité citable : affichée seulement sur sa page ; la page de l'index
       ne garde que le titre et le texte éventuel, les lettres sont au sommaire. -->
  <xsl:template match="tei:list[@type = 'index'][tei:head][@xml:id][not(ancestor::tei:item)][not(parent::*[local-name() = 'wrapper'])]" priority="60"/>
  <xsl:template match="tei:list[@type = 'index'][tei:head][@xml:id][not(ancestor::tei:item)][not(parent::*[local-name() = 'wrapper'])]" mode="fn" priority="60"/>
  <!-- note d'une lettre masquée : hors du pied de page (document entier, notes rassemblées par page : footnotes) -->
  <xsl:function name="cartu:lettre-cachee" as="xs:boolean" version="3.0">
    <xsl:param name="n" as="element()"/>
    <xsl:sequence select="exists($n/ancestor::tei:list[@type = 'index'][tei:head][@xml:id][not(ancestor::tei:item)][not(parent::*[local-name() = 'wrapper'])])"/>
  </xsl:function>
  <xsl:template match="tei:item//tei:pb | tei:pb[following-sibling::tei:item][parent::tei:list[@type = 'index'] or parent::*[local-name() = 'wrapper']]" priority="30" version="3.0">
    <xsl:param name="pb-en-tete" tunnel="yes" select="false()"/>
    <xsl:if test="$pb-en-tete and contains(@facs, 'gallica.bnf.fr')"><xsl:next-match/></xsl:if>
  </xsl:template>

  <!-- Blanc après un appel de note : espace insécable devant ; : ? ! », supprimé devant , . ) ].
       Appelée par le modèle des nœuds texte qui suivent une note et par la typographie de l'index. -->
  <xsl:function name="cartu:blanc-apres-note" as="xs:string" version="3.0">
    <xsl:param name="t" as="xs:string"/>
    <xsl:sequence select="if (matches($t, '^[ \t\r\n]+[;:?!»]')) then replace($t, '^[ \t\r\n]+', '&#160;')
      else if (matches($t, '^[ \t\r\n]+[,.)\]]')) then replace($t, '^[ \t\r\n]+', '')
      else $t"/>
  </xsl:function>

  <!-- Index : espace insécable avant ; : ? ! à l'affichage ; le TEI n'est pas touché. -->
  <xsl:template match="tei:item[parent::tei:list[@type = 'index'] or parent::*[local-name() = 'wrapper']]//text()" priority="25">
    <!-- Blanc final ôté quand le texte suivant (par-delà les commentaires de la conversion)
         commence par une ponctuation : « Jehan Berte <!-\- doublon -\-> ; » donnait « Berte  ; ». -->
    <!-- Le texte suivant, dans l'ordre du document et dans la même entrée : le blanc peut être
         au bout d'un élément (« <hi>Abbaye du Loir </hi>; »). -->
    <xsl:variable name="entree" select="ancestor::tei:item[1]"/>
    <xsl:variable name="suivi" select="exists((following::text()[normalize-space()])[1][ancestor::tei:item[1] is $entree][matches(., '^\s*[;:,.]')])"/>
    <xsl:variable name="t0" select="if ($suivi) then replace(., '\s+$', '') else string(.)"/>
    <xsl:if test="not($suivi and normalize-space(.) = '')">
      <!-- Après un appel de note, le blanc initial devient une espace insécable ou disparaît (cartu:blanc-apres-note). -->
      <xsl:call-template name="cartu-insecables"><xsl:with-param name="t" select="if (preceding-sibling::node()[1][self::tei:note]) then cartu:blanc-apres-note($t0) else $t0"/></xsl:call-template>
    </xsl:if>
  </xsl:template>
  <!-- <x>, étranger au TEI (reste de conversion) : seul le contenu est rendu. -->
  <xsl:template match="tei:x" priority="10"><xsl:apply-templates/></xsl:template>

  <!-- Précision de l'index : <ref type="note" target="#acte" n="@n de la note"> ou <ref type="dos" target="#acte"
       n="numéro de l'acte"> ; collée au renvoi qui la précède, les deux ne font qu'un lien. -->
  <xsl:function name="cartu:fondue" as="xs:boolean" version="3.0"
    xmlns:cartu="urn:cartu" xmlns:xs="http://www.w3.org/2001/XMLSchema">
    <xsl:param name="p" as="element()?"/>
    <xsl:sequence select="exists($p[self::tei:ref[@type = ('note', 'dos')][@target]][ancestor::tei:item])
      and exists($p/preceding-sibling::*[1][self::tei:ref[@target][not(@type = ('note', 'dos'))]])
      and (every $t in $p/preceding-sibling::text()[. &gt;&gt; $p/preceding-sibling::*[1]] satisfies matches($t, '^[\s,]*$'))"/>
  </xsl:function>

  <xsl:template name="cartu-lien-precision" version="3.0" xmlns:cartu="urn:cartu" exclude-result-prefixes="cartu">
    <xsl:param name="p" as="element()"/>
    <xsl:param name="numero" as="item()*"/>
    <xsl:variable name="acte" select="substring-after(normalize-space($p/@target), '#')"/>
    <xsl:variable name="dos" select="$p/@type = 'dos'"/>
    <xsl:variable name="n" select="normalize-space($p/@n)"/>
    <xsl:variable name="acte-n" select="if ($dos) then $n else substring-before($n, '_')"/>
    <xsl:variable name="numero-en-ligne" select="tokenize($n, '_')[last()]"/>
    <a class="cartu-renvoi{if ($dos) then ' cartu-renvoi-dos' else ' cartu-renvoi-note'}"
       href="{concat($document-base, cartu:res-de($acte), '?refId=', $acte, '#', if ($dos) then 'au-dos' else concat('note', $n))}"
       title="{if ($dos) then concat('Acte ', $acte-n, ' : note dorsale (mention au dos de l’acte)')
               else concat('Acte ', $acte-n, ' — dans le livre : note ', replace(normalize-space($p), '\D', ''),
                 ' (notes numérotées par page) ; ici : note ', $numero-en-ligne)}">
      <xsl:if test="exists($numero)">
        <span class="cartu-renvoi-acte"><xsl:sequence select="$numero"/></span>
        <xsl:text> </xsl:text>
      </xsl:if>
      <span class="cartu-renvoi-precision">
        <xsl:choose>
          <xsl:when test="$dos"><xsl:value-of select="normalize-space($p)"/></xsl:when>
          <xsl:otherwise>
            <xsl:text>note&#160;</xsl:text>
            <xsl:value-of select="$numero-en-ligne"/>
          </xsl:otherwise>
        </xsl:choose>
      </span>
    </a>
  </xsl:template>

  <!-- renvoi suivi de sa précision : un seul lien ; la virgule entre les deux disparaît avec eux -->
  <xsl:template match="tei:ref[@target][not(@type = ('note', 'dos'))][ancestor::tei:item][cartu:fondue(following-sibling::*[1])]"
    priority="30" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:call-template name="cartu-lien-precision">
      <xsl:with-param name="p" select="following-sibling::*[1]"/>
      <xsl:with-param name="numero"><xsl:apply-templates/></xsl:with-param>
    </xsl:call-template>
  </xsl:template>
  <xsl:template match="text()[ancestor::tei:item][matches(., '^[\s,]*$')][preceding-sibling::*[1][self::tei:ref[@target]]][cartu:fondue(following-sibling::*[1])]"
    priority="30" version="3.0" xmlns:cartu="urn:cartu"/>
  <!-- précision seule (son renvoi n'existe qu'en commentaire) : le lien porte le numéro de l'acte -->
  <xsl:template match="tei:ref[@type = ('note', 'dos')][@target][ancestor::tei:item]" priority="34" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:if test="not(cartu:fondue(.))">
      <xsl:call-template name="cartu-lien-precision">
        <xsl:with-param name="p" select="."/>
        <xsl:with-param name="numero" select="if (preceding-sibling::*[not(self::tei:ref[@type = ('note', 'dos')] or self::tei:hi[@rend = 'i'][matches(normalize-space(.), '^(note\s+\d+|n\.\s*dors\.)$')])][1][self::tei:ref[@target]]) then ()
            else if (@type = 'dos') then normalize-space(@n) else substring-before(normalize-space(@n), '_')"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

  <!-- Renvoi d'une note d'acte vers un autre acte (« n° 153, p. 348, n. 6 ») : <ref type="renvoi" target="#acte"
       n="@n de la note visée, s'il y en a une">. -->
  <xsl:template match="tei:ref[@type = 'renvoi'][starts-with(normalize-space(@target), '#')]" priority="34" version="3.0" xmlns:cartu="urn:cartu" exclude-result-prefixes="cartu">
    <xsl:variable name="acte" select="substring-after(normalize-space(@target), '#')"/>
    <xsl:variable name="n" select="normalize-space(@n)"/>
    <xsl:variable name="t" select="replace(string(.), '[\s&#160;]+', ' ')"/>
    <xsl:variable name="x" select="replace($t, '^.*?n°\s*(\d+).*$', '$1')"/>
    <a class="cartu-renvoi-interne"
       href="{concat($document-base, cartu:res-de($acte), '?refId=', $acte, if ($n != '') then concat('#note', $n) else '')}"
       title="{if ($n != '') then concat('Acte ', $x, ' — dans le livre : page ', replace($t, '^.*?pp?\.\s*(\d+).*$', '$1'),
                 ', note ', replace($t, '^.*n\.\s*(\d+)\s*$', '$1'), ' (notes numérotées par page) ; ici : note ', tokenize($n, '_')[last()])
               else concat('Acte ', $x)}">
      <xsl:value-of select="."/>
    </a>
  </xsl:template>

  <!-- Défauts de conversion des index corrigés à l'affichage.
       1. Vedette collée à sa parenthèse : « Adam(Adam, Adan) ». -->
  <xsl:template match="tei:item//text()[starts-with(., '(')][preceding-sibling::node()[1][self::tei:hi]]" priority="27" version="3.0">
    <xsl:text> </xsl:text>
    <xsl:next-match/>
  </xsl:template>
  <!-- 2. Point final pris dans le renvoi : « voir Lorteil. » soulignait le point avec le nom (729).
       Le point sort du lien. -->
  <xsl:template match="tei:ref[@type = 'see'][ancestor::tei:item][ends-with(normalize-space(.), '.')][not(following-sibling::node()[1][self::text()][matches(., '^[\s&#160;]*\.')])]" priority="27" version="3.0">
    <xsl:next-match/>
    <xsl:text>.</xsl:text>
  </xsl:template>
  <xsl:template match="tei:ref[@type = 'see'][ancestor::tei:item]//text()[ends-with(normalize-space(.), '.')]
      [. is (ancestor::tei:ref[@type = 'see'][1]//text()[normalize-space()])[last()]]" priority="27" version="3.0">
    <xsl:value-of select="replace(., '\.[\s&#160;]*$', '')"/>
  </xsl:template>
  <!-- 3. Renvoi « voir » sans @target (552 dans les deux index) : texte, pas un lien vide. -->
  <xsl:template match="tei:ref[@type = 'see'][not(normalize-space(@target))]" priority="26">
    <span class="see"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- Censier de l'Hôtel-Dieu (HDPAR-HD) : appels en exposants Unicode et paragraphes de notes deviennent des notes liées
       quand la note est dans la même entrée ; « ° » après un chiffre devient un o en exposant. -->
  <xsl:variable name="cartu-exposants" select="'¹²³⁴⁵⁶⁷⁸⁹'" version="3.0"/>
  <xsl:function name="cartu:est-notes" as="xs:boolean" version="3.0" xmlns:cartu="urn:cartu" xmlns:xs="http://www.w3.org/2001/XMLSchema">
    <xsl:param name="p" as="element()?"/>
    <xsl:sequence select="exists($p) and matches(normalize-space($p), '^(Notes\s*:\s*)?[¹²³⁴⁵⁶⁷⁸⁹]')"/>
  </xsl:function>

  <!-- texte : appels et ° -->
  <xsl:template match="tei:p[not(cartu:est-notes(.))]//text()[matches(., '[¹²³⁴⁵⁶⁷⁸⁹]|[ivxlcdmIVXLCDM0-9]°')][$resource = 'HDPAR-HD']" priority="28" version="3.0" xmlns:cartu="urn:cartu" exclude-result-prefixes="cartu">
    <xsl:variable name="p" select="ancestor::tei:p[1]"/>
    <xsl:analyze-string select="." regex="[¹²³⁴⁵⁶⁷⁸⁹]|(([ivxlcdmIVXLCDM0-9])°)">
      <xsl:matching-substring>
        <xsl:choose>
          <xsl:when test="regex-group(1) != ''"><xsl:value-of select="regex-group(2)"/><sup class="cartu-o">o</sup></xsl:when>
          <xsl:otherwise>
            <xsl:variable name="n" select="string(string-length(substring-before($cartu-exposants, .)) + 1)"/>
            <xsl:variable name="np" select="$p/following::tei:p[cartu:est-notes(.)][contains(., current())][1]"/>
            <xsl:choose>
              <xsl:when test="$np">
                <a class="noteref" href="#cn{generate-id($np)}-{$n}" id="cn{generate-id($np)}-{$n}_"><sup><xsl:value-of select="$n"/></sup></a>
              </xsl:when>
              <xsl:otherwise><sup class="cartu-appel"><xsl:value-of select="$n"/></sup></xsl:otherwise>
            </xsl:choose>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:matching-substring>
      <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

  <!-- paragraphe de notes : des notes séparées -->
  <xsl:template match="tei:p[cartu:est-notes(.)][$resource = 'HDPAR-HD']" priority="28" version="3.0" xmlns:cartu="urn:cartu" exclude-result-prefixes="cartu">
    <xsl:variable name="np" select="."/>
    <div class="cartu-notes-page">
      <xsl:analyze-string select="replace(normalize-space(.), '^Notes\s*:\s*', '')" regex="([¹²³⁴⁵⁶⁷⁸⁹])\s*([^¹²³⁴⁵⁶⁷⁸⁹]*)">
        <xsl:matching-substring>
          <xsl:variable name="n" select="string(string-length(substring-before($cartu-exposants, regex-group(1))) + 1)"/>
          <!-- l'appel est-il dans cette entrée ? (un paragraphe qui précède et porte ce chiffre,
               dont ce paragraphe de notes est le premier à le porter ensuite) -->
          <xsl:variable name="appel" select="$np/preceding::tei:p[not(cartu:est-notes(.))][contains(., regex-group(1))][following::tei:p[cartu:est-notes(.)][contains(., regex-group(1))][1] is $np][1]"/>
          <div class="note" id="cn{generate-id($np)}-{$n}">
            <xsl:choose>
              <xsl:when test="$appel"><a class="noteback" href="#cn{generate-id($np)}-{$n}_"><xsl:value-of select="$n"/>. </a></xsl:when>
              <xsl:otherwise><span class="noteback"><xsl:value-of select="$n"/>. </span></xsl:otherwise>
            </xsl:choose>
            <!-- « n° 857, 860 » : chaque numéro mène à l'acte du cartulaire -->
            <xsl:analyze-string select="replace(regex-group(2), '\s*—\s*$', '')" regex="(n°\s*)((\d+)(\s*,\s*\d+)*)">
              <xsl:matching-substring>
                <xsl:value-of select="regex-group(1)"/>
                <xsl:analyze-string select="regex-group(2)" regex="\d+">
                  <xsl:matching-substring>
                    <a href="{concat($document-base, 'HDPAR-HD?refId=HDPAR-HD_', format-number(number(.), '0000'))}"><xsl:value-of select="."/></a>
                  </xsl:matching-substring>
                  <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
                </xsl:analyze-string>
              </xsl:matching-substring>
              <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
            </xsl:analyze-string>
          </div>
        </xsl:matching-substring>
      </xsl:analyze-string>
    </div>
  </xsl:template>

  <!-- acte : ancre de la mention au dos (premier paragraphe « Au dos… »), cible des « n. dors. » -->
  <xsl:template match="tei:p[starts-with(normalize-space(tei:hi[1]), 'Au dos')]
      [not(preceding::tei:p[starts-with(normalize-space(tei:hi[1]), 'Au dos')]
        [ancestor::*[self::tei:text[@xml:id] or local-name() = 'wrapper'][1] is current()/ancestor::*[self::tei:text[@xml:id] or local-name() = 'wrapper'][1]])]"
    priority="20" version="3.0">
    <!-- id simple : la page d'un acte n'en montre qu'un (dans le fragment servi, l'acte n'a plus
         son tei:text, donc plus son xml:id) -->
    <div class="cartu-dos" id="au-dos">
      <xsl:next-match/>
    </div>
  </xsl:template>

  <!-- Espacements de l'index à l'affichage : insécables fondues, « ( ?) » → « (?) », pas de blanc avant , ou .,
       typographie française, une sous-entrée par ligne (« ; — » ouvre une ligne). -->
  <xsl:template name="cartu-insecables" version="3.0">
    <xsl:param name="t"/>
    <xsl:variable name="e1" select="replace($t, '[ \t\r\n]*&#160;[ \t\r\n]*', '&#160;')"/>
    <xsl:variable name="e2" select="replace($e1, '\([\s&#160;]*\?[\s&#160;]*\)', '(?)')"/>
    <xsl:variable name="e3" select="replace(replace(replace(replace($e2, '([^\s&#160;])\s+,', '$1,'), '^\s+,', ','), '^[\s&#160;]+\.([^.]|$)', '.$1'), '([^\s&#160;.])\s+\.([^.]|$)', '$1.$2')"/>
    <xsl:variable name="e4" select="replace(replace($e3, '^\s*([;:?!])', '&#160;$1'), '([^\s&#160;(])\s*([;:?!])', '$1&#160;$2')"/>
    <!-- CGPA-RE et SGPA-AB : sous-entrées en ligne, toute « — » ouvre une ligne. -->
    <!-- CGPA-RE : sous-entrée faite de seuls numéros sur la même ligne, avec « , » ; « — Vide », « — Cf. », « — Lege » aussi. -->
    <xsl:variable name="chiffres" select="$resource = 'CGPA-RE' and matches(string((following::text()[normalize-space()])[1]), '^\s*\d')"/>
    <xsl:variable name="e5" select="if ($chiffres) then replace($e4, '[\s&#160;]*[;,]?[\s&#160;]*—[\s&#160;]*$', ', ') else $e4"/>
    <xsl:analyze-string select="$e5" regex="{if ($resource = ('CGPA-RE', 'SGPA-AB')) then '([;.,]?)[\s&#160;]*—([\s&#160;]*(Vide|vide|Cf\.|Lege)([\s&#160;]|$))?' else '(;)[\s&#160;]*—'}">
      <xsl:matching-substring><xsl:value-of select="regex-group(1)"/><xsl:choose><xsl:when test="regex-group(2) != ''"><xsl:text> —</xsl:text><xsl:value-of select="regex-group(2)"/></xsl:when><xsl:otherwise><br class="cartu-sous"/><xsl:text>—</xsl:text></xsl:otherwise></xsl:choose></xsl:matching-substring>
      <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

  <!-- Séparateur entre deux numéros d'actes : toujours « , » (le TEI garde « ; » et le tome dans ref/@n). -->
  <!-- Sauf quand « ; » sépare deux tomes (« I, 249 ; III, 71 »). -->
  <xsl:template match="tei:item/text()[normalize-space(.) = ';'][preceding-sibling::*[1][self::tei:ref]][following-sibling::*[1][self::tei:ref]]
      [substring-before(substring-after(preceding-sibling::*[1]/@target, '#'), '_') = substring-before(substring-after(following-sibling::*[1]/@target, '#'), '_')]" priority="30">
    <xsl:text>, </xsl:text>
  </xsl:template>

  <!-- « voir » collé au nom qui le suit dans le TEI : une espace entre les deux -->
  <xsl:template match="tei:item//tei:hi[@rend = 'i'][matches(normalize-space(.), '^[Vv]oir( aussi)?$')][following-sibling::node()[1][self::*]]" priority="20">
    <xsl:next-match/>
    <xsl:text> </xsl:text>
  </xsl:template>
  <!-- Rappel d'une note déjà appelée dans l'acte : même numéro, vers la même note. -->
  <xsl:template match="tei:ref[@type = 'note-ref'][starts-with(@target, '#')]" priority="40">
    <a class="noteref" href="{@target}"><sup><xsl:value-of select="replace(id(substring(@target, 2))/@n, '^.*_', '')"/></sup></a>
  </xsl:template>
  <!-- Sans cible, ou vers l'acte 1 de l'hôtel-Dieu de Pontoise, en commentaire dans le TEI : texte sans lien. -->
  <xsl:template match="tei:ref[@target = ('', '#HDPO-HD_0001')]" priority="40"><xsl:apply-templates/></xsl:template>
  <!-- Section de la note liminaire de Saint-Magloire : la page est la partie entière, la section sert d'ancre. -->
  <xsl:template match="tei:ref[matches(@target, '^#SMPA-AB-01_front_0004_')]" priority="40">
    <a href="SMPA-AB?refId=SMPA-AB-01_front_0004{@target}"><xsl:apply-templates/></a>
  </xsl:template>
  <!-- « voir » à plusieurs cibles (homonymes) ou sans page de lettre (@corresp) : texte sans lien.
       Saint-Magloire, tome I : homonymes voisins dans la même lettre, lien vers le premier. -->
  <xsl:template match="tei:ref[@type = 'see'][normalize-space(@target)][not(@corresp) or contains(normalize-space(@target), ' ') and not(contains(@target, '#SMPA-AB-01_'))]" priority="26">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Index de NDPA-EG-04 : le tome visé par le lien (NDPA-EG-03 → III) précède le numéro quand il change dans l'entrée. -->
  <xsl:template match="tei:ref[@target][not(@type = 'see')][ancestor::tei:item][matches(@target, '^#NDPA-EG-0\d_')]" priority="29" version="3.0">
    <xsl:variable name="tome" select="substring(@target, 11, 1)"/>
    <xsl:variable name="avant" select="preceding-sibling::tei:ref[@target][not(@type = 'see')][1]"/>
    <xsl:if test="empty($avant) or substring($avant/@target, 11, 1) != $tome">
      <span class="cartu-tome">
        <xsl:value-of select="('I', 'II', 'III', 'IV')[xs:integer($tome)]" xmlns:xs="http://www.w3.org/2001/XMLSchema"/>
      </span>
      <xsl:text>, </xsl:text>
    </xsl:if>
    <xsl:next-match/>
  </xsl:template>

  <!-- Renvois dont la cible n'existe nulle part (#NON_TROUVE, numéros hors du tome, pages inexistantes) : rendus en texte. -->


  <xsl:template match="tei:ref[@target][contains(
        '|#NON_TROUVE|#NDPA-EG-03_0365|#NDPA-EG-03_1095|#NDPA-EG-03_1096|#NDPA-EG-03_1722|#NDPA-EG-03_1723|#page195|#page197|#page204|#page209|',
        concat('|', normalize-space(@target), '|'))]" priority="30">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Cible interne qui n'est pas une page du site (ancre de page, article de censier) : @corresp nomme la page qui la
       contient. Résultat : () = lien par défaut vers la cible ; '' = pas de lien ; sinon l'adresse. -->
  <!-- ressource d'un identifiant : « NDPA-EG-03_0219 » → NDPA-EG ; sinon la ressource servie -->
  <xsl:function name="cartu:res-de" as="xs:string" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:param name="id" as="xs:string"/>
    <xsl:sequence select="if (matches($id, '^[A-Z]{4,5}-[A-Z]{2}(-\d+)?_')) then replace($id, '^([A-Z]{4,5}-[A-Z]{2})(-\d+)?_.*$', '$1') else $resource"/>
  </xsl:function>
  <xsl:function name="cartu:href-cible" as="xs:string?" version="3.0" xmlns:cartu="urn:cartu">
    <xsl:param name="r" as="element()"/>
    <xsl:variable name="cible" select="normalize-space(string($r/@target))"/>
    <xsl:variable name="unite" select="normalize-space(string($r/@corresp))"/>
    <xsl:choose>
      <xsl:when test="starts-with($cible, '#') and starts-with($unite, '#')">
        <xsl:sequence select="concat($document-base, cartu:res-de(substring($cible, 2)), '?refId=', substring($unite, 2), $cible)"/>
      </xsl:when>
      <xsl:when test="starts-with($cible, '#')"/>
      <xsl:when test="$resource = ''"/>
      <xsl:when test="matches($cible, '^\d+$')">
        <xsl:sequence select="''"/>
      </xsl:when>
      <xsl:otherwise/>
    </xsl:choose>
  </xsl:function>

  <!-- Renvois de Sonzogni vers l'Inventaire et les actes du Cartulaire blanc : ressource = nom du fichier. -->
  <xsl:template match="tei:ref[matches(@target, '^(ISD-vol\d|beaurain|dugny|pierrefitte|rueil|saint-martin|tremblay|ully)\.xml#')]" priority="32">
    <a href="{$document-base}{substring-before(@target, '.xml')}?refId={substring-after(@target, '#')}"><xsl:apply-templates/></a>
  </xsl:template>

  <xsl:template match="tei:ref[@target]">
   <xsl:choose>
     <!-- URL absolue : lien externe, avant le cas @type='see'. -->
     <xsl:when test="starts-with(@target, 'http://') or starts-with(@target, 'https://')">
       <a href="{@target}" target="_blank" rel="noopener noreferrer">
         <xsl:apply-templates/>
       </a>
     </xsl:when>
     <xsl:when test="@type = 'see'">
       <!-- cible « #id » ou « INDEX-X.xml#id », la première s'il y en a plusieurs : on garde l'id -->
       <xsl:variable name="ancre" select="replace(tokenize(normalize-space(@target), ' ')[1], '^.*#', '')"/>
       <!-- Index sur une seule page (index-complet) : le renvoi vise la page de l'index, sur l'entrée. -->
       <xsl:variable name="refId" select="if (contains(@corresp, '#')) then substring-after(@corresp, '#') else string(@corresp)"/>
       <!-- liste d'un index général → INDEX-LIEUX / INDEX-PERSONNES ; sinon « SMPA-AB-01_rs_0386 » → SMPA-AB -->
       <xsl:variable name="idDoc" select="if (starts-with($refId, 'index_lieu_liste_')) then 'INDEX-LIEUX' else if (starts-with($refId, 'index_personne_liste_')) then 'INDEX-PERSONNES' else replace(substring-before($ancre, '_'), '^([A-Z]{4,5}-[A-Z]{2})-\d+$', '$1')"/>
       <xsl:variable name="url" select="concat($document-base, $idDoc, '?refId=', $refId, '#', $ancre)"/>
      
       <a href="{$url}">
        <xsl:apply-templates/>
    </a>
   </xsl:when>
     <xsl:otherwise>
       <xsl:variable name="idActe" select="substring-after(@target, '#')"/>
    <!-- « SMPA-AB-01_0266 » → SMPA-AB (ressource fusionnée) ; l'identifiant d'acte reste celui du tome. -->
    <xsl:variable name="idDoc"  select="replace(substring-before($idActe, '_'), '^([A-Z]{4,5}-[A-Z]{2})-\d+$', '$1')"/>
    <xsl:variable name="url" select="concat($document-base, $idDoc, '?refId=', $idActe)"/>
    <!-- Cible résolue (ancre de page → unité#ancre ; numéro de page → acte). -->
    <xsl:variable name="resolue" select="cartu:href-cible(.)"/>
    <xsl:choose>
      <xsl:when test="exists($resolue) and $resolue = ''"><xsl:apply-templates/></xsl:when>
      <xsl:when test="exists($resolue)">
        <a href="{$resolue}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise>
        <a href="{$url}">
          <xsl:apply-templates/>
        </a>
      </xsl:otherwise>
    </xsl:choose>
     </xsl:otherwise>
   </xsl:choose>
</xsl:template>

  <!-- Nom du texte lié à son entrée d'index : @ref = l'entrée, @corresp = la page de lettre qui la contient. -->
  <xsl:template match="tei:rs[not(ancestor::tei:item)][starts-with(normalize-space(@ref), '#')][starts-with(normalize-space(@corresp), '#')]" priority="25" version="3.0" xmlns:cartu="urn:cartu" exclude-result-prefixes="cartu">
    <xsl:variable name="id" select="substring-after(normalize-space(@ref), '#')"/>
    <a class="rs linkToIndex" href="{concat($document-base, cartu:res-de($id), '?refId=', substring-after(normalize-space(@corresp), '#'), '#', $id)}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- Note dont @n est une seule lettre minuscule : traitée comme apparat critique, avec les modèles génériques. -->
  <xsl:template
    match="tei:note[string-length(normalize-space(@n)) = 1 and contains('abcdefghijklmnopqrstuvwxyz', normalize-space(@n))]"
    priority="20">
    <xsl:call-template name="noteref"/>
  </xsl:template>

  <!-- ==== Images des témoins et des folios : a.pb.facs avec data-source (image) et data-manifest (manifeste IIIF),
       lus par dots-vue pour ouvrir la visionneuse sur le bon folio ==== -->

  <xsl:template name="cartulaires-pb-label" version="3.0">
    <xsl:variable name="norm" select="normalize-space(@n)"/>
    <xsl:choose>
      <xsl:when test="starts-with(@ed, 'frantext')"/>
      <xsl:when test="$norm = ''"/>
      <xsl:when test="contains('[({', substring($norm, 1,1))">
        <xsl:value-of select="$norm"/>
      </xsl:when>
      <xsl:when test="@ana">[<xsl:value-of select="@ana"/>]</xsl:when>
      <xsl:when test="@ed">[<xsl:value-of select="@n"/>]</xsl:when>
      <!-- Notation tome + page (« 3_0101 », « t1_p067 », « I. 9 ») : « t. III, p. 101 », comme la colonne Page. -->
      <xsl:when test="matches($norm, '^(t?\d+_p?\d+|[IVX]+\.\s*\d+)$')">{<xsl:value-of select="replace(edt:page-libelle(edt:tome-page($norm)), ' ', '&#160;')"/>}</xsl:when>
      <xsl:when test="@n != '' and contains('0123456789IVXDCM', substring(@n,1,1))">{p.&#160;<xsl:value-of select="@n"/>}</xsl:when>
      <xsl:otherwise>[<xsl:value-of select="@n"/>]</xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="cartulaires-manifest-url">
    <xsl:param name="witness" select="."/>
    <xsl:choose>
      <xsl:when test="$witness/@corresp"><xsl:value-of select="$witness/@corresp"/></xsl:when>
      <xsl:when test="contains($witness/@source, '/manifests/')"><xsl:value-of select="$witness/@source"/></xsl:when>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:pb[@facs]" priority="10">
    <xsl:variable name="id">
      <xsl:call-template name="id"/>
    </xsl:variable>
    <xsl:variable name="witnessManifest">
      <xsl:call-template name="cartulaires-manifest-url">
        <xsl:with-param name="witness" select="ancestor::tei:text[1]/tei:front//tei:witness[@corresp or contains(@source, '/manifests/')][1]"/>
      </xsl:call-template>
    </xsl:variable>
    <!-- Ancre de la page sur un span vide et non sur le lien, que dots-vue remplace par sa vignette. -->
    <xsl:if test="$id != ''">
      <span class="pb-ancre" id="{$id}"/>
    </xsl:if>
    <a class="pb facs">
      <xsl:attribute name="href"><xsl:value-of select="@facs"/></xsl:attribute>
      <!-- Page d'un PDF (#page=N) : nouvel onglet, pas de visionneuse. -->
      <xsl:if test="not(contains(@facs, 'iiif'))">
        <xsl:attribute name="target">_blank</xsl:attribute>
        <xsl:attribute name="rel">noopener</xsl:attribute>
      </xsl:if>
      <xsl:if test="@corresp or contains(@source, '/manifests/') or $witnessManifest != ''">
        <xsl:attribute name="data-manifest">
          <xsl:choose>
            <xsl:when test="@corresp"><xsl:value-of select="@corresp"/></xsl:when>
            <xsl:when test="contains(@source, '/manifests/')"><xsl:value-of select="@source"/></xsl:when>
            <xsl:otherwise><xsl:value-of select="$witnessManifest"/></xsl:otherwise>
          </xsl:choose>
        </xsl:attribute>
      </xsl:if>
      <xsl:call-template name="cartulaires-pb-label"/>
    </a>
  </xsl:template>

  <xsl:template match="tei:pb[not(@facs)]" priority="10">
    <xsl:variable name="firstPbId" select="generate-id(ancestor::tei:text[1]//tei:pb[1])"/>
    <xsl:variable name="graphicUrl" select="ancestor::tei:text[1]/tei:body//tei:graphic[@url][1]/@url"/>
    <xsl:variable name="graphicSource" select="ancestor::tei:text[1]/tei:body//tei:graphic[@source][1]/@source"/>
    <xsl:variable name="witnessFacs" select="ancestor::tei:text[1]/tei:front//tei:witness[starts-with(normalize-space(@facs), 'http')][1]/@facs"/>
    <xsl:variable name="witnessSource" select="ancestor::tei:text[1]/tei:front//tei:witness[@source][1]/@source"/>
    <xsl:variable name="witnessManifest">
      <xsl:call-template name="cartulaires-manifest-url">
        <xsl:with-param name="witness" select="ancestor::tei:text[1]/tei:front//tei:witness[@corresp or contains(@source, '/manifests/')][1]"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="firstWitnessFacs" select="substring-before(concat(normalize-space($witnessFacs), ' '), ' ')"/>
    <xsl:variable name="image">
      <xsl:choose>
        <xsl:when test="$graphicUrl != ''"><xsl:value-of select="$graphicUrl"/></xsl:when>
        <xsl:when test="starts-with($firstWitnessFacs, 'http')"><xsl:value-of select="$firstWitnessFacs"/></xsl:when>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="source">
      <xsl:choose>
        <xsl:when test="$graphicSource != ''"><xsl:value-of select="$graphicSource"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="$witnessSource"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="generate-id(.) = $firstPbId and $image != ''">
        <xsl:variable name="id">
          <xsl:call-template name="id"/>
        </xsl:variable>
        <xsl:variable name="mixed" select="../text()[normalize-space(.) != '']"/>
        <xsl:if test="$mixed != ''">
          <xsl:text> </xsl:text>
        </xsl:if>
        <a class="pb facs">
          <xsl:if test="$id != ''">
            <xsl:attribute name="id"><xsl:value-of select="$id"/></xsl:attribute>
          </xsl:if>
          <xsl:attribute name="href"><xsl:value-of select="$image"/></xsl:attribute>
          <xsl:if test="$witnessManifest != ''">
            <xsl:attribute name="data-manifest"><xsl:value-of select="$witnessManifest"/></xsl:attribute>
          </xsl:if>
          <xsl:call-template name="cartulaires-pb-label"/>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <xsl:choose>
          <!-- Masque le marqueur {p. N} quand le pb est le tout premier élément d'un acte :
               on évite l'enchaînement « n° d'acte » puis « n° de page » en tête. -->
          <xsl:when test="parent::tei:text[@xml:id] and not(preceding-sibling::*)"/>
          <xsl:otherwise>
            <xsl:call-template name="pb"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Image du manuscrit témoin : même contrat HTML que les <pb facs>. -->
  <!-- Seuls les @facs en ligne (http…) donnent un lien ; un nom de fichier seul est traité comme un témoin sans image. -->
  <xsl:template match="tei:witness[starts-with(normalize-space(@facs), 'http')]" priority="10">
    <xsl:variable name="firstFacs" select="substring-before(concat(normalize-space(@facs), ' '), ' ')"/>
    <xsl:variable name="manifestUrl">
      <xsl:call-template name="cartulaires-manifest-url"/>
    </xsl:variable>
    <li>
      <xsl:call-template name="atts"/>
      <xsl:if test="@n">
        <small class="n">
          <xsl:call-template name="cartulaires-siglum"/>
        </small>
        <xsl:text> </xsl:text>
      </xsl:if>
      <xsl:apply-templates/>
      <xsl:text> </xsl:text>
      <!-- Édition imprimée (Internet Archive) : libellé « Voir l'édition ». -->
      <xsl:variable name="libelle" select="if (contains(@source, 'archive.org/details/')) then 'Voir l''édition' else 'Voir le cartulaire'"/>
      <a class="pb facs witness-facs-link" title="{$libelle}" aria-label="{$libelle}">
        <xsl:attribute name="href"><xsl:value-of select="$firstFacs"/></xsl:attribute>
        <xsl:if test="$manifestUrl != ''">
          <xsl:attribute name="data-manifest"><xsl:value-of select="$manifestUrl"/></xsl:attribute>
        </xsl:if>
        <span class="sr-only"><xsl:value-of select="$libelle"/></span>
      </a>
    </li>
  </xsl:template>

  <!-- Lien externe dans un témoin : nouvel onglet, pour ne pas quitter l'édition. -->
  <xsl:template match="tei:witness//tei:ref[starts-with(@target, 'http')]" priority="12">
    <a href="{@target}" target="_blank" rel="noopener">
      <xsl:if test="@type = 'archives-nationales'">
        <xsl:attribute name="class">lien-archives-nationales</xsl:attribute>
        <xsl:attribute name="title">Voir aux Archives nationales</xsl:attribute>
      </xsl:if>
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- Cote d'un manuscrit témoin liée à Biblissima (<ref type="biblissima">) : la cote reste du texte, suivie d'un logo
       vers le portail (2e URL de @target, sinon la 1re, entité data). Style dans cartulaires.customFonts.css. -->
  <xsl:template match="tei:witness//tei:ref[@type = 'biblissima'][starts-with(@target, 'http')]" priority="13">
    <xsl:variable name="urls" select="tokenize(normalize-space(@target), ' ')"/>
    <xsl:apply-templates/>
    <a class="cartu-biblissima" href="{($urls[contains(., 'portail.biblissima.fr')], $urls[1])[1]}" target="_blank" rel="noopener"
       title="Notice du manuscrit dans Biblissima" aria-label="Notice du manuscrit dans Biblissima"/>
  </xsl:template>

  <!-- ==== C2-TEMOINS-FIN ==== -->
  <!-- ==== Présentation des actes : numéro (div.docNum) avant le cartouche d'en-tête ;
       sigles des témoins suivis d'un point dans le tableau de la tradition ==== -->

  <!-- Sigle d'un temoin, suivi d'un point (« B. », « a. »). -->
  <xsl:template name="cartulaires-siglum">
    <xsl:variable name="n" select="normalize-space(@n)"/>
    <xsl:value-of select="$n"/>
    <xsl:if test="substring($n, string-length($n)) != '.'">
      <xsl:text>.</xsl:text>
    </xsl:if>
  </xsl:template>

  <!-- Cartouche d'entete d'acte : numero d'acte en 1re ligne, puis le reste comme chez hteiml. -->
  <xsl:template match="tei:group/tei:text/tei:front | dts:wrapper/tei:text/tei:front" priority="12">
    <xsl:variable name="el">
      <xsl:choose>
        <xsl:when test="$format = 'html5'">header</xsl:when>
        <xsl:otherwise>div</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <!-- Page de début absente du fragment : reprise de la citation du témoin édité et de sa première image. -->
    <xsl:variable name="temoin-page" select="(.//tei:witness[@ana = 'edited'][starts-with(normalize-space(@facs), 'http')])[1]"/>
    <xsl:variable name="page-debut" version="3.0"
      select="if ($temoin-page) then replace(normalize-space(string-join($temoin-page//text(), '')), '^.*[\s,]p\.\s*([IVX]+\.\s*)?(\d+)[^\d]*?(-.*)?$', '$2') else ''"/>
    <!-- Sauf si le <front> ou le premier <pb> de l'acte porte déjà cette image (sinon deux vignettes identiques). -->
    <xsl:variable name="image-debut" select="substring-before(concat(normalize-space($temoin-page/@facs), ' '), ' ')"/>
    <xsl:if test="../parent::dts:wrapper and not(../tei:pb[following-sibling::tei:front]) and not(.//tei:pb[normalize-space(@facs) = $image-debut]) and not((..//tei:pb)[1][normalize-space(@facs) = $image-debut]) and matches($page-debut, '^\d+$')" version="3.0">
      <xsl:variable name="image" select="substring-before(concat(normalize-space($temoin-page/@facs), ' '), ' ')"/>
      <a class="pb facs" href="{$image}">
        <xsl:if test="$temoin-page/@corresp">
          <xsl:attribute name="data-manifest" select="$temoin-page/@corresp"/>
        </xsl:if>
        <xsl:text>{p.&#160;</xsl:text>
        <xsl:value-of select="$page-debut"/>
        <xsl:text>}</xsl:text>
      </a>
    </xsl:if>
    <xsl:element name="{$el}" namespace="http://www.w3.org/1999/xhtml">
      <xsl:call-template name="atts"/>
      <!-- Censier de l'Hôtel-Dieu : @n = rang (exigé par le schéma), pas affiché. -->
      <xsl:if test="normalize-space(../@n) != '' and not(contains(../@xml:id, '_censier'))">
        <div class="docNum">
          <xsl:value-of select="normalize-space(../@n)"/>
        </div>
      </xsl:if>
      <!-- Articles d'un censier : ni tableau des témoins ni « D'après ». -->
      <xsl:variable name="censier" select="exists(ancestor::tei:group[contains(@xml:id, 'censier')])"/>
      <!-- Censier en texte continu : sa tradition s'affiche. -->
      <xsl:apply-templates select="node()"/>
      <!-- mention « D'apres <temoin edite> », comme chez hteiml -->
      <!-- Un seul « D'après » : le premier témoin suivi. -->
      <!-- Catalogue Sonzogni : tous les témoins suivis sont nommés (« Texte d'après d et e »). -->
      <xsl:variable name="suivis" select=".//tei:witness[@ana='edited']"/>
      <xsl:if test="not($censier)">
        <xsl:choose>
          <xsl:when test="starts-with(../@xml:id, 'sonzogni_') and count($suivis) gt 1">
            <div class="according">
              <xsl:text>D'après </xsl:text>
              <xsl:value-of select="string-join($suivis[position() lt last()]/@n, ', ')"/>
              <xsl:text> et </xsl:text>
              <xsl:value-of select="$suivis[last()]/@n"/>
              <xsl:text>.</xsl:text>
            </div>
          </xsl:when>
          <xsl:otherwise>
            <xsl:apply-templates select="(.//tei:witness[@ana='edited'])[1]" mode="according"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
    </xsl:element>
  </xsl:template>

  <!-- Temoins sans image : meme sortie que hteiml, sigle suivi d'un point. -->
  <xsl:template match="tei:listWit/tei:witness[not(starts-with(normalize-space(@facs), 'http'))]" priority="11">
    <li>
      <xsl:call-template name="atts"/>
      <xsl:if test="@n">
        <small class="n">
          <xsl:call-template name="cartulaires-siglum"/>
        </small>
        <xsl:text> </xsl:text>
      </xsl:if>
      <xsl:if test="@xml:id and not(tei:label)">
        <i>
          <xsl:call-template name="witid"/>
        </i>
        <xsl:text> </xsl:text>
      </xsl:if>
      <!-- Lien vers le manuscrit numérisé du témoin (@source), sauf un @source de manifeste IIIF (bloc des témoins). -->
      <xsl:choose>
        <!-- Renvoi à une page d'un PDF : seul « p. N » final est lié. -->
        <xsl:when test="matches(@source, '\.pdf#page=') and text()[last()][empty(following-sibling::*)]
                        and matches(string(text()[last()]), 'p\.[\s&#xA0;]*[0-9]')">
          <xsl:variable name="src" select="normalize-space(@source)"/>
          <xsl:apply-templates select="node() except text()[last()]"/>
          <xsl:analyze-string select="string(text()[last()])" regex="^(.*)(p\.[\s&#xA0;]*[0-9]+(-[0-9]+)?)(.*)$" flags="s">
            <xsl:matching-substring>
              <xsl:value-of select="regex-group(1)"/>
              <a class="witness-source-link" target="_blank" rel="noopener" title="Voir la page dans le PDF" href="{$src}">
                <xsl:value-of select="regex-group(2)"/>
              </a>
              <xsl:value-of select="regex-group(4)"/>
            </xsl:matching-substring>
            <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
          </xsl:analyze-string>
        </xsl:when>
        <xsl:when test="@source and not(contains(@source, '/manifests/'))">
          <a class="witness-source-link" target="_blank" rel="noopener"
             title="Voir le document numérisé">
            <xsl:attribute name="href"><xsl:value-of select="normalize-space(@source)"/></xsl:attribute>
            <xsl:apply-templates/>
          </a>
          <!-- Témoins sans image relevée ; ceux qui ont @facs passent par le modèle tei:witness[@facs]. -->
        </xsl:when>
        <xsl:otherwise><xsl:apply-templates/></xsl:otherwise>
      </xsl:choose>
    </li>
  </xsl:template>

  <!-- ==== V5-PRESENTATION-FIN ==== -->
  <!-- SSCO-AB, « Table du cartulaire » : tableau N° | Pièce | Date | Folio | Page en trois parties ;
       la pièce et la page mènent à l'unité visée quand le TEI porte la cible. -->


  <!-- ==== 4. Mécanismes communs : liens vers les anciens sites ÉLEC ==== -->

  <!-- Liens vers les anciens sites ÉLEC -->
  <!-- Le texte affiché (identifiant de la publication d'origine) est gardé ; la cible devient la route locale. -->
  <!-- Tomes fusionnés : le lien vise la ressource et, s'il reste un identifiant de tome, le tome ({base}NDPA-EG?refId=NDPA-EG-03). -->
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][matches(normalize-space(.), '^http://elec\.enc\.sorbonne\.fr/cartulaires/(MAUB-AB|NDPA-EG|SCCO-AB|SMPA-AB)(-\d+)?$')]" priority="14">
    <xsl:variable name="cible" select="substring-after(normalize-space(.), '/cartulaires/')"/>
    <a class="idno d5-local" href="{$document-base}{replace($cible, '-\d+$', '')}{if (matches($cible, '-\d+$') and not(starts-with($cible, 'NDPA-EG'))) then concat('?refId=', $cible) else ''}"><xsl:apply-templates/></a>
  </xsl:template>
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://elec.enc.sorbonne.fr/cartulaires/SAPC-AB']" priority="14">
    <a class="idno d5-local" href="{$document-base}SAPC-AB"><xsl:apply-templates/></a>
  </xsl:template>
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://elec.enc.sorbonne.fr/cartulaires/SMMI-AB']" priority="14">
    <a class="idno d5-local" href="{$document-base}SMMI-AB"><xsl:apply-templates/></a>
  </xsl:template>
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://elec.enc.sorbonne.fr/cartulaires/VNDP-AB']" priority="14">
    <a class="idno d5-local" href="{$document-base}VNDP-AB"><xsl:apply-templates/></a>
  </xsl:template>
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://elec.enc.sorbonne.fr/cartulaires/vauxcernay/']" priority="14">
    <a class="idno d5-local" href="{$document-base}NDVC-AB"><xsl:apply-templates/></a>
  </xsl:template>
  <!-- D5-FIN -->

  <!-- ==== Pages Édition et tableaux des cartulaires ==== -->
  <!-- Page Édition (unité group) : titre et présentation du groupe ; la liste des actes est le sommaire de dots-vue. -->
  <xsl:template version="3.0" match="tei:group[parent::*[local-name() = 'wrapper']][.//tei:text]" priority="30">
    <div class="group">
      <xsl:if test="@xml:id"><xsl:attribute name="id" select="@xml:id"/></xsl:if>
      <xsl:if test="tei:head"><h1 class="head"><xsl:apply-templates select="tei:head/node()"/></h1></xsl:if>
      <xsl:apply-templates select="tei:argument"/>
      <!-- Texte du groupe qui n'est pas une unité citable (text sans xml:id) : absent du sommaire, il s'affiche ici. -->
      <xsl:apply-templates select="tei:text[not(@xml:id)]"/>
      <!-- Censiers : leurs articles ne sont pas des actes ; la page du groupe est leur seule page. -->
      <!-- Plan dépliable des titres du censier, avec liens vers les titres. -->
      <xsl:if test="contains(@xml:id, 'censier') and exists(.//tei:div[@type = 'section']/tei:head)">
        <details class="censier-plan">
          <summary>Plan du censier</summary>
          <ul style="display: block">
            <xsl:for-each select=".//tei:div[@type = 'section']/tei:head">
              <xsl:variable name="t" select="normalize-space(string-join(.//text()[not(ancestor::tei:note)], ''))"/>
              <li class="censier-plan-niveau-{if (@rend = 'sc') then '1' else '2'}">
                <a href="#ct-{generate-id(.)}"><xsl:value-of select="if (string-length($t) gt 110) then concat(substring($t, 1, 105), '…') else $t"/></a>
              </li>
            </xsl:for-each>
          </ul>
        </details>
      </xsl:if>
      <xsl:apply-templates select="self::tei:group[contains(@xml:id, 'censier')]/tei:text[@xml:id]"/>
    </div>
  </xsl:template>


  <!-- clé de comparaison d'un titre : sans casse, accents, espaces ni ponctuation (le disque peut avoir
       des titres recassés pas encore réingérés : « LIBER NONUS.LITTERÆ » = « Liber nonus. Litteræ ») -->

  <!-- Pages de regroupement servies sans leurs actes : rendu de base et sommaire de dots-vue. -->


  <!-- Page de l'édition, sous ses différentes notations (« 67 », « page 67 », « t1_p067 », « 1_0003 », « I. 9 ») → (tome, page). -->
  <xsl:function version="3.0" name="edt:tome-page" as="xs:string*" xmlns:xs="http://www.w3.org/2001/XMLSchema">
    <xsl:param name="n" as="xs:string"/>
    <xsl:variable name="romains" select="('I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X')"/>
    <xsl:analyze-string select="normalize-space($n)" regex="^(?:t?(\d+)_p?|([IVX]+)\.\s*|page\s+)?0*(\d+)$">
      <xsl:matching-substring>
        <xsl:sequence select="(if (regex-group(1) != '') then string(number(regex-group(1))) else if (regex-group(2) != '') then string(index-of($romains, regex-group(2))[1]) else '', regex-group(3))"/>
      </xsl:matching-substring>
      <xsl:non-matching-substring><xsl:sequence select="('', .)"/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:function>
  <xsl:function version="3.0" name="edt:page-libelle" as="xs:string" xmlns:xs="http://www.w3.org/2001/XMLSchema">
    <xsl:param name="tp" as="xs:string*"/>
    <xsl:variable name="romains" select="('I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X')"/>
    <xsl:sequence select="if ($tp[1] != '' and $tp[2] castable as xs:integer) then concat('t. ', $romains[xs:integer($tp[1])], ', p. ', $tp[2]) else if ($tp[2] castable as xs:integer) then concat('p. ', $tp[2]) else string($tp[2])"/>
  </xsl:function>

  <!-- Tableaux des cartulaires, sur le module commun tableau-filtrable.xsl (classes tf-*) : table de l'édition,
       table chronologique, appendice en inventaire, annexes de SAPC-AB ; les intertitres deviennent une colonne filtrable. -->

  <!-- ==== Tableaux des introductions : rendu hteiml (table.table), avec trois adaptations ==== -->
  <!-- Le saut de page entre deux lignes doit être une ligne du tableau. Priorité 12 pour passer avant
       les modèles généraux de tei:pb (priorité 10) ; next-match appelle ensuite le modèle normal du folio. -->
  <xsl:template match="tei:table[not(ancestor::tei:text[parent::tei:group])]/tei:pb" priority="12" version="3.0">
    <tr class="cartu-tm-pb">
      <td colspan="{max((1, for $r in ../tei:row return sum(for $c in $r/tei:cell return if ($c/@cols) then xs:integer($c/@cols) else 1)))}"><xsl:next-match/></td>
    </tr>
  </xsl:template>
  <!-- Cellules courtes : éviter les retours à la ligne sur les numéros, sigles et cotes. -->
  <xsl:template match="tei:table[not(ancestor::tei:text[parent::tei:group])]//tei:cell[not(@cols &gt; 1)][string-length(normalize-space(.)) le 14]" priority="5" version="3.0">
    <xsl:variable name="cell"><xsl:next-match/></xsl:variable>
    <xsl:for-each select="$cell/*">
      <xsl:copy>
        <xsl:copy-of select="@* except @class"/>
        <xsl:attribute name="class" select="normalize-space(string-join((@class, 'cartu-court'), ' '))"/>
        <xsl:copy-of select="node()"/>
      </xsl:copy>
    </xsl:for-each>
  </xsl:template>
  <!-- Une ligne de titre avec total (ex. « XIe siècle | 5 ») reste un intertitre, même en tête du tableau. -->
  <xsl:template match="tei:table[not(ancestor::tei:text[parent::tei:group])]/tei:row[@role = 'label'][tei:cell[matches(normalize-space(.), '^\d+$')]]" priority="5" version="3.0">
    <xsl:variable name="row"><xsl:next-match/></xsl:variable>
    <xsl:for-each select="$row/*">
      <xsl:copy>
        <xsl:copy-of select="@* except @class"/>
        <xsl:attribute name="class" select="normalize-space(string-join((@class, 'cartu-tm-partie'), ' '))"/>
        <xsl:copy-of select="node()"/>
      </xsl:copy>
    </xsl:for-each>
  </xsl:template>



  <!-- Date de tri AAAA-MM-JJ : année, puis mois et jour s'ils la suivent ; date incomplète = 1er du mois ou de l'année ;
       « xive s. » = 1301-01-01 ; aucune année = '' (fin du tri). -->

  <!-- ==== Appendice en inventaire (VNDP-AB_back) : N° | Rubrique | Lieu | Article ; le lieu vient de « apud X, » ==== -->
  <xsl:template match="(tei:div[@type = 'appendice'] | *[local-name() = 'wrapper'][not(tei:teiHeader)][matches(normalize-space(tei:head[1]), '^appendice', 'i')])
      [tei:div][every $d in tei:div satisfies empty($d/*[not(self::tei:head or self::tei:p or self::tei:pb)])]" priority="27" version="3.0">
    <section class="cartu-appendice">
      <xsl:if test="self::tei:div/@xml:id"><xsl:attribute name="id" select="@xml:id"/></xsl:if>
      <h1 class="head"><xsl:apply-templates select="tei:head[1]/node()[not(self::tei:pb)]"/></h1>
        <xsl:apply-templates select="tei:div"/>
    </section>
  </xsl:template>


  <!-- ==== Annexes de SAPC-AB : abbesses et sceaux ; la sous-rubrique d'un sceau passe dans la colonne Rubrique ==== -->
  <xsl:template match="tei:div[@type = 'annexes'][.//tei:div/tei:head[matches(normalize-space(.), 'SCEAUX', 'i')]]" priority="28" version="3.0">
    <section class="cartu-annexes">
      <xsl:if test="@xml:id"><xsl:attribute name="id" select="@xml:id"/></xsl:if>
      <h1 class="head"><xsl:apply-templates select="tei:head[1]/node()"/></h1>
      <xsl:for-each select="tei:div">
        <xsl:choose>
          <xsl:when test="not(tei:div) and tei:p[chr:liste-num(.)]">
            <xsl:call-template name="chr:annexes-liste"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:call-template name="chr:annexes-sceaux"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:for-each>
    </section>
  </xsl:template>



  <xsl:template version="3.0" name="chr:annexes-liste">
    <section class="cartu-appendice cartu-annexes-liste">
      <h2 class="head"><xsl:apply-templates select="tei:head[1]/node()"/></h2>
      <xsl:apply-templates select="tei:p"/>
    </section>
  </xsl:template>

  <xsl:template version="3.0" name="chr:annexes-sceaux">
    <section class="cartu-appendice cartu-annexes-sceaux">
      <h2 class="head"><xsl:apply-templates select="tei:head[1]/node()"/></h2>
      <xsl:apply-templates select="tei:p"/>
      <xsl:apply-templates select="tei:div"/>
    </section>
  </xsl:template>






  <!-- abbesse : « 6 Jeanne 1ère, 1253-1254.. » -->
  <xsl:function version="3.0" name="chr:liste-num" as="xs:boolean">
    <xsl:param name="p" as="element()"/>
    <xsl:sequence select="matches(normalize-space(string($p)), '^\d+\s+.+,\s*\d{3,4}\s*[–-]\s*\d{3,4}\.*$')"/>
  </xsl:function>


  <!-- Titre portant une note hors de tout tei:text : son bloc de notes est ajouté après le rendu, s'il n'y est pas. -->
  <xsl:template match="(tei:group[parent::*[local-name() = 'wrapper']] | *[local-name() = 'wrapper'])[tei:head//tei:note]" priority="31" version="3.0">
    <xsl:variable name="rendu">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:copy-of select="$rendu"/>
    <xsl:if test="not($rendu//*[@class = 'footnotes'])">
      <section class="footnotes">
        <xsl:for-each select="tei:head//tei:note">
          <xsl:call-template name="note"/>
        </xsl:for-each>
      </section>
    </xsl:if>
  </xsl:template>

  <!-- Liens vers les anciens sites (*.enc.sorbonne.fr) : le texte seul ; les réécritures vers dots-vue passent avant. -->
  <xsl:template match="tei:ref[matches(@target, '^https?://([a-z0-9-]+\.)*enc\.sorbonne\.fr')]
                       | tei:ptr[matches(@target, '^https?://([a-z0-9-]+\.)*enc\.sorbonne\.fr')]" mode="#all" version="3.0" priority="1">
    <xsl:choose>
      <xsl:when test="normalize-space(.) != '' or *"><xsl:apply-templates mode="#current"/></xsl:when>
      <xsl:otherwise><xsl:value-of select="@target"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
  <xsl:template match="tei:idno[matches(normalize-space(.), '^https?://([a-z0-9-]+\.)*enc\.sorbonne\.fr')]" mode="#all" version="3.0" priority="1">
    <span class="idno"><xsl:value-of select="normalize-space(.)"/></span>
  </xsl:template>

</xsl:transform>
