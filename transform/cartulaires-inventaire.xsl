<?xml version="1.0" encoding="UTF-8"?>
<xsl:transform version="1.1"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns="http://www.w3.org/1999/xhtml"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="tei">
  <!-- ==== 0. DÉCLARATIONS : imports, sortie, paramètres, variables, clés, fonctions ==== -->

  <!-- Saint-Denis : surcharge de hteiml, reconstruite le 13/10/2026 en partant du rendu
       hteiml nu.

       Les actes du Cartulaire blanc reprennent le DOM du site historique (Pleade,
       saint-denis.enc.sorbonne.fr) : h1.tei-doc-title, p.tei-docDate, div.tei-summary,
       div.tei-tradition (p.tei-docs-orig / -cop / -edi, div.indiqué-ig), div.tei-comments,
       div.tei-transcription, de sorte que la CSS de Pleade (theme/css/module-tei.css)
       s'y applique.

       Reprises telles quelles de la feuille précédente (rien n'est retiré) : appels et
       corps des notes, apparat (leçon + appel, note en marge et en pied comme dans
       dots-vue), renvois entre actes, vers l'Inventaire général, vers les pages du site,
       vers le Du Cange, corrections de renvois faux (rueil, ully), images (folios,
       illustrations), notices de l'Inventaire, index des auteurs d'actes, recherche.

       Version 1.1 gardée : plusieurs tests comparent une chaîne à un nombre (mode de
       compatibilité). -->
  <xsl:import href="../../renderers/hteiml/xsl/tei2html.xsl"/>

  <xsl:variable name="elec-base" select="'/elec'"/>

  <xsl:variable name="sd-fichiers" select="$elec-base"/>

  <!-- 2026-10-19 : les sept chapitres du Cartulaire blanc sont servis par le projet cartulaires,
       l'Inventaire général (ISD-vol1-3) et les pages du site par le projet saint-denis. Liens
       relatifs à /elec/<projet>/document/<ressource>, justes depuis l'un et l'autre projet. -->
  <xsl:variable name="sd-vers-chapitres" select="'../../cartulaires/document/'"/>
  <!-- 2026-11-24 : les pages du site (saint-denis-site) sont elles aussi passées dans les cartulaires : le projet
       saint-denis est vide. -->
  <xsl:variable name="sd-vers-sd" select="'../../cartulaires/document/'"/>
  <!-- 2026-12-01 : image Nakala d'une page de l'Inventaire → même page aux Archives nationales (table à côté de la feuille) -->
  <xsl:variable name="isd-an" select="document(resolve-uri('cartulaires-inventaire-an.xml', static-base-uri()))"/>
  <xsl:key name="isd-an" match="Q{}p" use="@nakala"/>
  <!-- 2026-11-24 : l'Inventaire général (ISD-vol1-3, avec son introduction, ses images et son index des auteurs)
       quitte le projet saint-denis pour la collection « Chartes médiévales de l'abbaye de Saint-Denis » des
       cartulaires, à côté du Cartulaire blanc. -->
  <xsl:variable name="sd-vers-isd" select="'../../cartulaires/document/'"/>

  <xsl:template match="tei:div[@type = 'ecarte'][@rend = 'hors-sommaire']" priority="30"/>

  <xsl:output indent="no"/>


  <xsl:variable name="sd-images" select="'../../images/saint-denis/'"/>


  <xsl:variable name="sd-chapitres" select="' beaurain dugny pierrefitte rueil saint-martin tremblay ully '"/>

  <xsl:variable name="sd-renvois-corriges" select="' rueil-acte101=rueil-acte44 rueil-acte103=rueil-acte46 rueil-acte108=rueil-acte51 rueil-acte110=rueil-acte53 rueil-acte111=rueil-acte54 rueil-acte112=rueil-acte55 rueil-acte115=rueil-acte58 rueil-acte117=rueil-acte60 rueil-acte120=rueil-acte63 rueil-acte121=rueil-acte64 rueil-acte122=rueil-acte65 rueil-acte123=rueil-acte66 rueil-acte125=rueil-acte68 rueil-acte127=rueil-acte70 rueil-acte71=rueil-acte16a rueil-acte73=rueil-acte17 rueil-acte76=rueil-acte20 rueil-acte77=rueil-acte21 rueil-acte79=rueil-acte23 rueil-acte84=rueil-acte28a rueil-acte85=rueil-acte28b rueil-acte88=rueil-acte31 rueil-acte90=rueil-acte33 rueil-acte94=rueil-acte37 rueil-acte96=rueil-acte39 rueil-acte97=rueil-acte40 rueil-acte98=rueil-acte41 ully-acte140=ully-acte40 '"/>

  <!-- ==== 1. HISTORIQUE : surcharge reprise de la feuille de l'ÉLEC (rendu du texte de l'édition) ==== -->




  <!-- ==== 2. BLOCS HTEIML GÉNÉRIQUES : enveloppe dts:wrapper, notes, apparat critique, bibliographie (listBibl) ==== -->






  <xsl:template match="*[local-name() = 'wrapper']">
    <xsl:apply-templates/>
  </xsl:template>







  <!-- ==== 3. PROPRE AU PROJET ==== -->








  <xsl:template name="id">
    <xsl:param name="prefix"/>
    <xsl:param name="suffix"/>
    <xsl:choose>
      <xsl:when test="(self::tei:app or self::tei:div) and not(@xml:id) and ancestor::tei:text[@xml:id]">
        <xsl:value-of select="$prefix"/>
        <xsl:value-of select="ancestor::tei:text[@xml:id][1]/@xml:id"/>
        <xsl:choose>
          <xsl:when test="self::tei:app">
            <xsl:text>-app</xsl:text>
            <xsl:number count="tei:app" level="any" from="tei:text[@xml:id]"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>-div</xsl:text>
            <xsl:number count="tei:div" level="any" from="tei:text[@xml:id]"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:value-of select="$suffix"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates select="." mode="id">
          <xsl:with-param name="prefix" select="$prefix"/>
          <xsl:with-param name="suffix" select="$suffix"/>
        </xsl:apply-templates>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>




  <xsl:template match="tei:text/tei:body" priority="12">
    <div class="tei-doc-body"><xsl:apply-templates/></div>
  </xsl:template>



  <xsl:template match="tei:text">
    <xsl:param name="level" select="count(ancestor::tei:group)"/>
    <article>
      <xsl:attribute name="id">
        <xsl:call-template name="id"/>
      </xsl:attribute>
      <xsl:call-template name="atts"/>
      <xsl:apply-templates select="*">
        <xsl:with-param name="level" select="$level +1"/>
      </xsl:apply-templates>
      <xsl:if test="not(tei:group)">
        <xsl:variable name="notes-cont" select="."/>
        <xsl:for-each select="/">
          <xsl:call-template name="footnotes">
            <xsl:with-param name="cont" select="$notes-cont"/>
            <xsl:with-param name="pb" select="()"/>
          </xsl:call-template>
        </xsl:for-each>
      </xsl:if>
    </article>
  </xsl:template>

  <xsl:template match="tei:div[@type='part']" priority="12">
    <section class="sd-part">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <h1 class="head sd-part-title"><xsl:value-of select="tei:head[1]"/></h1>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </section>
  </xsl:template>

  <xsl:template match="tei:div[@type='subpart']" priority="12">
    <section class="sd-subpart">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <h2 class="head sd-subpart-title"><xsl:value-of select="tei:head[1]"/></h2>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </section>
  </xsl:template>

  <xsl:template match="tei:div[@type='page']" priority="12">
    <article class="sd-static-page">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <xsl:if test="@corresp">
        <xsl:attribute name="data-legacy-source"><xsl:value-of select="@corresp"/></xsl:attribute>
      </xsl:if>
      <!-- titre de la page : déjà dans le sommaire de dots-vue, non répété ici -->
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </article>
  </xsl:template>

  <xsl:template match="tei:p[starts-with(@rend,'heading-h2')]" priority="12">
    <xsl:element name="{if (generate-id(.) = generate-id(ancestor::tei:div[@type='page'][1]//tei:p[starts-with(@rend,'heading-h2')][1])) then 'h1' else 'h2'}">
      <xsl:attribute name="class">head sd-legacy-h2</xsl:attribute>
      <xsl:apply-templates/>
    </xsl:element>
  </xsl:template>


  <xsl:template match="tei:ab[@type = 'legacy-inline']" priority="12">
    <xsl:apply-templates/>
  </xsl:template>



  <xsl:template match="tei:div[@type = 'notice']" priority="14">
    <article class="isd-notice" id="{@xml:id}" data-pdf="">
      <!-- 2026-11-26 (Maxime) : porte-documents et boutons PDF retirés de la tête de notice ; à leur place, « Image de
           l'acte » et « Édition de l'acte » (rubrique « Correspondance avec le cartulaire blanc ») ; depuis le 2026-12-01,
           « Édition de l'acte » seule (voir isd-acte-liens). Exports EAD et PDF :
           dans le panneau « Notice » de dots-vue (2026-12-01, cartulaires.customJs.js bloc 4). -->
      <xsl:call-template name="isd-acte-liens"><xsl:with-param name="forme" select="'tete'"/></xsl:call-template>
      <h3 class="isd-notice-head"><xsl:apply-templates select="tei:head[1]/node()"/></h3>
      <!-- 2026-11-26 (Maxime : « le lien vers les AN mais pas la vignette dots-vue ») : le pb n'est que dans la notice qui
           ouvre la page de l'imprimé (567 notices sur 1 196 au t. 1) ; les autres reçoivent la vignette de leur première
           page, tirée du lien « Édition réalisée d'après … pages 882 et 883 » (image Nakala du tome), rendue par le modèle
           tei:pb ci-dessous avec le manifeste du tome. -->
      <xsl:if test="not(tei:pb)">
        <xsl:variable name="ref" select="(tei:list[@type = 'gloss']/tei:item[starts-with(normalize-space(preceding-sibling::tei:label[1]), 'Édition réalisée')]
            //tei:ref[matches(@target, 'nkl\.(3071p6i6|e8ead29u|27fah120)/')])[1]"/>
        <xsl:if test="$ref">
          <xsl:variable name="ll" select="if (contains($ref/@target, '3071p6i6')) then '1189' else if (contains($ref/@target, 'e8ead29u')) then '1190' else '1191'"/>
          <xsl:variable name="pb" as="element()">
            <tei:pb n="{normalize-space($ref)}" facs="{$ref/@target}"
                    corresp="https://cartulaires-2fe77c.gitpages.huma-num.fr/manifests/saint-denis-LL{$ll}.json"/>
          </xsl:variable>
          <xsl:apply-templates select="$pb"/>
        </xsl:if>
      </xsl:if>
      <xsl:apply-templates select="node() except tei:head[1]"/>
      <xsl:call-template name="isd-pied-notes"/>
    </article>
  </xsl:template>

  <!-- 2026-11-16 : renvois de l'Inventaire d'une notice à une autre (ancien site : ead.html?c=ISD-vol1_notice139) -->
  <xsl:template match="tei:ref[contains(@target, 'ead.html?')][contains(@target, 'c=ISD-vol')]" priority="17">
    <!-- ead.html?c=ISD-vol1_notice139 (même tome) ou ead.html?id=ISD-vol1&c=ISD-vol1_notice635 (autre tome) -->
    <xsl:variable name="id" select="substring-before(concat(substring-after(@target, 'c=ISD-vol'), '&amp;'), '&amp;')"/>
    <a class="sd-internal" href="{$sd-vers-isd}ISD-vol{substring-before($id, '_')}?refId=ISD-vol{$id}"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- 2026-11-25 : « Indiqué : Sonzogni, n° 22 » → acte du catalogue de Sonzogni (sonzogni.xml#sonzogni_022) -->
  <xsl:template match="tei:ref[starts-with(@target, 'sonzogni.xml#')]" priority="17">
    <a class="sd-internal" href="{$sd-vers-sd}sonzogni?refId={substring-after(@target, '#')}"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- 2026-12-01 (Maxime : « s'il y a des renvois dans les notices, essaye de faire le lien si possible », puis « tu peux
       modifier le TEI ») : dans les « Références données par l'Inventaire général », les pages citées portent un
       <ref target="image de la page"> posé dans le TEI : Cartulaire blanc (« Au second tome du cartulaire blanc p. 523 »,
       image Nakala, rendue par le modèle des renvois Nakala), Doublet 1625 et Mabillon, De re diplomatica (« Doublet
       p. 556 », « Diplomatique p. 469 », images Internet Archive, modèle ci-dessous). Même rendu que les renvois
       « page N (tome N) » de la rubrique « Correspondance avec le cartulaire blanc » : image dépliable. -->
  <xsl:template match="tei:ref[starts-with(@target, 'https://iiif.archive.org/')]" priority="18">
    <details class="sd-folio">
      <summary><span class="sd-folio-libelle"><xsl:apply-templates/></span></summary>
      <img class="sd-folio-img" loading="lazy" src="{@target}" alt="{normalize-space(..)}"/>
    </details>
  </xsl:template>

  <!-- Un <details> (image dépliable) ne peut pas vivre dans un <p> HTML : le navigateur ferme le paragraphe avant lui,
       d'où « … cartulaire blanc p. » / « ▸ 523 » sur deux lignes (même défaut, plus ancien, dans « la copie figure » /
       « page 523 (tome 2) »). Le paragraphe de notice qui porte une image dépliable sort donc en div.p. -->
  <xsl:template match="tei:div[@type = 'notice']/tei:p | tei:div[@type = 'notice']//tei:div[@type = ('regeste', 'related-material', 'bibliography', 'inventory-note', 'editorial-note')]/tei:p" priority="19">
    <xsl:variable name="rendu"><xsl:next-match/></xsl:variable>
    <xsl:choose>
      <xsl:when test="$rendu/*:p[.//*:details] and count($rendu/node()[not(self::text()[normalize-space() = ''])]) = 1">
        <div>
          <xsl:copy-of select="$rendu/*:p/@*"/>
          <xsl:copy-of select="$rendu/*:p/node()"/>
        </div>
      </xsl:when>
      <xsl:otherwise><xsl:copy-of select="$rendu"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- dates des notices (TEI refait depuis l'EAD) : deux modèles hteiml de même priorité visent tei:date (XTDE0540) -->
  <xsl:template match="tei:div[@type = 'notice']//tei:date" priority="15">
    <span class="date"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- 2026-11-16 : notes de l'Inventaire (TEI refait depuis l'EAD), rendues comme dans les cartulaires : appel en exposant,
       corps au bas de la notice (section.footnotes, mise en forme par les blocs communs « apparat » et « notes » de la CSS) ;
       notes de l'Inventaire manuscrit (lettres, comme sur l'ancien site) dans le bandeau p.apparatus, notes de l'éditeur
       (chiffres) en aside.note. hteiml n'écrit pas le corps des notes d'un fragment, d'où ces modèles. Identifiant d'une
       note : notice + -ms- ou -n- + rang (une même lettre peut revenir dans deux rubriques). -->
  <xsl:template match="tei:div[@type = 'notice']//tei:note[@type = ('inventaire', 'editeur')]" priority="20">
    <xsl:variable name="id"><xsl:call-template name="isd-note-id"/></xsl:variable>
    <a class="noteref{if (@type = 'inventaire') then ' app-ref' else ''}" href="#{$id}" id="{$id}_"><sup><xsl:value-of select="@n"/></sup></a>
  </xsl:template>

  <xsl:template name="isd-note-id">
    <xsl:variable name="notice" select="ancestor::tei:div[@type = 'notice'][1]"/>
    <xsl:variable name="type" select="@type"/>
    <xsl:value-of select="concat($notice/@xml:id, if ($type = 'inventaire') then '-ms-' else '-n-',
                          count(preceding::tei:note[@type = $type][ancestor::tei:div[@type = 'notice'][1] is $notice]) + 1)"/>
  </xsl:template>

  <xsl:template name="isd-pied-notes">
    <xsl:variable name="ms" select=".//tei:note[@type = 'inventaire']"/>
    <xsl:variable name="ed" select=".//tei:note[@type = 'editeur']"/>
    <xsl:if test="$ms or $ed">
      <section class="footnotes">
        <xsl:if test="$ms">
          <p class="apparatus">
            <xsl:for-each select="$ms">
              <xsl:variable name="id"><xsl:call-template name="isd-note-id"/></xsl:variable>
              <span class="note" id="{$id}"><a class="" href="#{$id}_"><xsl:value-of select="@n"/></a><xsl:text> </xsl:text><span class="gloss"><xsl:apply-templates/></span></span>
            </xsl:for-each>
          </p>
        </xsl:if>
        <xsl:for-each select="$ed">
          <xsl:variable name="id"><xsl:call-template name="isd-note-id"/></xsl:variable>
          <aside class="note" id="{$id}"><a class="noteback" href="#{$id}_"><xsl:value-of select="@n"/>. </a><xsl:apply-templates/></aside>
        </xsl:for-each>
      </section>
    </xsl:if>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'section']" priority="14">
    <section class="isd-section" id="{@xml:id}">
      <!-- intitulé de la section : déjà dans le sommaire de dots-vue, non répété ici -->
      <xsl:apply-templates select="node() except tei:head[1]"/>
    </section>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'notice']/tei:label[@type = 'section']" priority="14">
    <xsl:if test="normalize-space(.) != ''">
      <xsl:apply-templates select="tei:pb"/>
      <p class="isd-rubrique">
        <xsl:apply-templates select="node()[local-name() != 'pb']"/>
      </p>
    </xsl:if>
  </xsl:template>

  <!-- Rubrique de notice encodée en div typée : intitulé rendu comme label type="section", puis son contenu. -->
  <xsl:template match="tei:div[@type = 'notice']//tei:div[@type = ('regeste', 'related-material', 'bibliography', 'inventory-note', 'editorial-note')]" priority="20">
    <xsl:for-each select="tei:head[1][normalize-space(.) != '']">
      <xsl:apply-templates select="tei:pb"/>
      <p class="isd-rubrique"><xsl:apply-templates select="node()[local-name() != 'pb']"/></p>
    </xsl:for-each>
    <xsl:apply-templates select="node() except tei:head[1]"/>
  </xsl:template>

  <!-- Cote de l'Inventaire et portée d'une référence (page, numéro, tome) : texte seul, balisage pour la recherche. -->
  <xsl:template match="tei:div[@type = 'notice']//tei:idno[@type = 'cote'] | tei:div[@type = 'notice']//tei:bibl/tei:biblScope" priority="20">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Personnes, lieux, montants, dates, genres et latin des rubriques : texte seul, balisage pour la recherche. -->
  <xsl:template match="tei:div[@type = 'notice']//tei:div[@type = ('regeste', 'related-material', 'bibliography', 'inventory-note', 'editorial-note')]
                       //(tei:persName | tei:placeName | tei:measure | tei:date | tei:term[@type = 'genreform'] | tei:foreign)" priority="22">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Premier paragraphe d'une note de l'éditeur sans intitulé : sans retrait, comme après un intitulé. -->
  <xsl:template match="tei:div[@type = 'notice']//tei:div[@type = 'editorial-note'][not(tei:head)]/tei:p[not(@rend)][not(preceding-sibling::*)]" priority="21">
    <p class="p noindent"><xsl:apply-templates/></p>
  </xsl:template>

  <!-- Liste de références d'une rubrique : une entrée par paragraphe, comme les paragraphes de notice. -->
  <xsl:template match="tei:div[@type = 'notice']//tei:list[@type = 'bibliography']" priority="20">
    <xsl:for-each select="tei:item">
      <xsl:variable name="prec" select="preceding-sibling::tei:item[1]"/>
      <xsl:variable name="rendu">
        <p class="p{if ($prec) then '' else ' noindent'}">
          <xsl:apply-templates select="tei:bibl/node() | node()[not(self::tei:bibl)]"/>
        </p>
      </xsl:variable>
      <xsl:choose>
        <xsl:when test="$rendu/*:p[.//*:details]">
          <div><xsl:copy-of select="$rendu/*:p/@*"/><xsl:copy-of select="$rendu/*:p/node()"/></div>
        </xsl:when>
        <xsl:otherwise><xsl:copy-of select="$rendu"/></xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'notice']" mode="a" priority="14">
    <xsl:param name="class"/>
    <a>
      <xsl:attribute name="href"><xsl:call-template name="href"/></xsl:attribute>
      <xsl:if test="$class">
        <xsl:attribute name="class"><xsl:value-of select="$class"/></xsl:attribute>
      </xsl:if>
      <xsl:call-template name="isd-intitule"/>
    </a>
  </xsl:template>

  <xsl:template name="isd-intitule">
    <xsl:for-each select="tei:head[not(@type = 'sub')] | tei:label[@type = 'section'][not(following-sibling::*[1][self::tei:p[starts-with(@rend, 'note-')]])][not(normalize-space(.) = 'Références ajoutées par l’éditeur')]
        | tei:div[@type = ('regeste', 'related-material', 'bibliography', 'inventory-note')]/tei:head[1]">
      <xsl:choose>
        <xsl:when test="self::tei:head[parent::tei:div[@type = 'notice']]"><xsl:apply-templates select="." mode="title"/></xsl:when>
        <xsl:otherwise><xsl:value-of select="normalize-space(.)"/></xsl:otherwise>
      </xsl:choose>
      <xsl:if test="position() != last()">
        <xsl:variable name="norm" select="normalize-space(.)"/>
        <xsl:variable name="last" select="substring($norm, string-length($norm))"/>
        <xsl:if test="translate($last, '.;:?!»', '') != ''">. </xsl:if>
      </xsl:if>
    </xsl:for-each>
  </xsl:template>

  <xsl:template match="tei:list[@type = 'gloss'][ancestor::tei:div[@type = 'notice']]" priority="14">
    <dl class="isd-champs">
      <xsl:for-each select="tei:label">
        <dt><xsl:apply-templates/></dt>
        <dd>
          <xsl:choose>
            <xsl:when test="normalize-space(.) = 'URL de cette page'">
              <xsl:call-template name="isd-permalien">
                <xsl:with-param name="brut" select="normalize-space(following-sibling::tei:item[1])"/>
                <xsl:with-param name="secours" select="following-sibling::tei:item[1]/node()"/>
              </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
              <xsl:apply-templates select="following-sibling::tei:item[1]/node()"/>
            </xsl:otherwise>
          </xsl:choose>
        </dd>
      </xsl:for-each>
      <!-- 2026-11-26 (Maxime) : liens vers l'image et l'édition de l'acte dans les métadonnées de la notice.
           2026-12-01 (Maxime : « l'export EAD et PDF dans la notice, pas ici ») : les exports EAD et PDF quittent le
           texte pour le panneau « Notice » de dots-vue (ligne « Exports », à côté du TEI et du HTML), posés par
           cartulaires.customJs.js (bloc 4). -->
      <!-- 2026-12-01 : lien au Cartulaire blanc (édition de l'acte ou tome de la copie), dernière ligne ; voir isd-acte-liens -->
      <xsl:for-each select="ancestor::tei:div[@type = 'notice'][1][current() is (.//tei:list[@type = 'gloss'])[1]]">
        <xsl:call-template name="isd-acte-liens"><xsl:with-param name="forme" select="'dl'"/></xsl:call-template>
      </xsl:for-each>
    </dl>
  </xsl:template>

  <!-- 2026-11-26 : « Image de l'acte » = première page de la copie au Cartulaire blanc (« la copie figure page 537
       (tome 1) », image Nakala) ; « Édition de l'acte » = acte(s) édité(s) du Cartulaire blanc (« L'édition de l'acte
       existe déjà sous le(s) numéro(s) : Beaurain 1 »), adresse calculée par le modèle des renvois au Cartulaire blanc.
       forme 'tete' : liens en tête de notice ; 'dl' : lignes dt/dd des métadonnées. Contexte : la notice.
       2026-12-01 (Maxime : « image de l'acte, c'est bizarre, ça fait redite… ça renvoie à l'image et pas à l'acte ») :
       la même image figurait trois fois (bouton de tête, ligne des métadonnées, rubrique « Correspondance avec le
       cartulaire blanc ») et le bouton promettait l'acte. Choix retenu : en tête, « Édition de l'acte » seule, quand le
       Cartulaire blanc édite l'acte (470 notices) ; l'image reste dans la rubrique seulement, comme sur l'ancien site ;
       la forme 'dl' n'est plus appelée (puis, le même jour : lien au Cartulaire blanc dans les métadonnées, plus rien en tête). -->
  <xsl:template name="isd-acte-liens">
    <xsl:param name="forme"/>
    <!-- La rubrique a deux formes : label type="section" suivi de ses paragraphes (TEI publié) ou div type="related-material"
         (TEI resémantisé, chantier en pause) ; les deux sont prises. -->
    <xsl:variable name="lab" select="(.//tei:label[@type = 'section'][contains(lower-case(.), 'cartulaire blanc')])[1]"/>
    <xsl:variable name="cb" select="tei:div[@type = 'related-material'][contains(lower-case(tei:head[1]), 'cartulaire blanc')]
        | $lab/following-sibling::*[not(self::tei:label[@type = 'section'])][preceding-sibling::tei:label[@type = 'section'][1] is $lab]"/>
    <xsl:variable name="imgs" select="$cb/descendant-or-self::tei:p[contains(., 'copie figure')]//tei:ref[starts-with(@target, 'http')][matches(normalize-space(.), 'tome\s*[12]')]"/>
    <xsl:variable name="eds" as="element()*">
      <xsl:for-each select="$cb//tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/cartulaire/tome')]">
        <xsl:variable name="rendu"><xsl:apply-templates select="."/></xsl:variable>
        <xsl:for-each select="($rendu//*:a[@href])[1]">
          <a class="sd-internal isd-lien-edition" href="{@href}" title="Édition de l'acte : {normalize-space(.)}"><xsl:value-of select="normalize-space(.)"/></a>
        </xsl:for-each>
      </xsl:for-each>
      <!-- 2026-12-08 (Maxime : « l'image est déjà dans l'acte du cartulaire blanc, juste faire le lien à l'acte ») : acte édité
           que la notice ne signale pas. Recherche faite sur les 1 894 notices sans « existe déjà sous le numéro » : 10 ont leur
           page de copie dans un acte édité, une seule est cet acte (n° 956 = Beaurain 87 : mêmes dates [1218, sept.-1222, mai],
           même objet, même page 575 ; l'édition dit « Analyse non retrouvée dans l'Inv. gén. »). Les 9 autres pages portent
           d'autres actes ; les 3 renvois « Inv. gén. » de la tradition (Beaurain 45, Pierrefitte 11, Rueil 54) ne
           concordent pas avec les notices 1354, 1520, 2739 (dates et objets différents) : non liés. -->
      <xsl:if test="@xml:id = 'ISD-vol1_notice956' and not($cb//tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/cartulaire/tome')])">
        <a class="sd-internal isd-lien-edition" href="{$sd-vers-sd}beaurain?refId=beaurain-acte87" title="Édition de l'acte : Beaurain 87">Beaurain 87</a>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <!-- 2026-12-01 / 2026-12-08 (Maxime) : plus rien en tête de notice ; le lien au Cartulaire blanc est une ligne
           des métadonnées, et la rubrique « Correspondance avec le cartulaire blanc » est retirée du corps de la notice.
           Acte édité au Cartulaire blanc (470 notices) : « Édition de l'acte » → l'acte. Acte seulement copié :
           « Cartulaire blanc » → le(s) tome(s) qui porte(nt) la copie (« Images du Cartulaire blanc », où la vignette
           ouvre Mirador), avec toutes les pages citées. -->
      <xsl:when test="$forme = 'dl' and exists($eds)">
        <dt>Édition de l'acte</dt>
        <dd>
          <xsl:for-each select="$eds">
            <xsl:if test="position() gt 1"> ; </xsl:if>
            <a class="sd-internal isd-lien-edition" href="{@href}" title="{@title}">Cartulaire blanc, <xsl:value-of select="."/></a>
          </xsl:for-each>
        </dd>
      </xsl:when>
      <xsl:when test="$forme = 'dl' and exists($imgs)">
        <dt>Cartulaire blanc</dt>
        <dd>
          <xsl:variable name="tomes" select="distinct-values(for $r in $imgs return replace(normalize-space($r), '^.*tome\s*([12]).*$', '$1'))"/>
          <xsl:for-each select="$tomes">
            <xsl:variable name="tome" select="."/>
            <xsl:variable name="pages" select="string-join(for $r in $imgs[matches(normalize-space(.), concat('tome\s*', $tome))] return normalize-space(replace(normalize-space($r), '\s*\(tome\s*[12]\)', '')), ', ')"/>
            <xsl:variable name="cote" select="if ($tome = '1') then '1157' else '1158'"/>
            <xsl:if test="position() gt 1"><xsl:text> ; </xsl:text></xsl:if>
            <div class="isd-cb-reference">
              <span class="isd-cb-reference-label">Tome <xsl:value-of select="$tome"/> (Archives nationales, LL <xsl:value-of select="$cote"/>), <xsl:value-of select="$pages"/></span>
              <span class="isd-cb-reference-vignettes">
                <xsl:for-each select="$imgs[matches(normalize-space(.), concat('tome\s*', $tome))]">
                  <a class="pb" href="{@target}" data-manifest="https://cartulaires-2fe77c.gitpages.huma-num.fr/manifests/saint-denis-LL{$cote}.json"/>
                </xsl:for-each>
              </span>
            </div>
          </xsl:for-each>
        </dd>
      </xsl:when>
    </xsl:choose>
  </xsl:template>

  <!-- 2026-12-08 (Maxime) : rubrique « Correspondance avec le cartulaire blanc » supprimée du corps de la notice ;
       ses renvois sont déjà dans les métadonnées (isd-acte-liens, qui la lit dans le TEI, laissé intact). -->
  <xsl:template match="tei:div[@type = 'notice']//tei:div[@type = 'related-material'][contains(lower-case(tei:head[1]), 'cartulaire blanc')]" priority="30"/>
  <xsl:template match="tei:div[@type = 'notice']//tei:p[contains(., 'existe déjà sous le')]
                       [.//tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/cartulaire/tome')]]" priority="30"/>

  <!-- 2026-12-01 (Maxime : « les search c'est pas des search, regarde l'application de base ») : sur l'ancien site, un
       terme de notice (type d'auteur d'acte, type de document) n'ouvrait pas une recherche plein texte : il affichait la
       liste des notices DU TOME qui portent ce terme dans ce champ (docsearch-term.xsp?r=ISD-vol1&f=lfauteursactes
       |lfgenreform ; « roi de France » = 205 notices au t. I). Le bouton porte le champ et le terme ; la liste est
       construite au clic par cartulaires.customJs.js (bloc 3) depuis le TEI du tome. Remplace le lien du 2026-11-19 vers
       la recherche plein texte (../search?mode=fulltext). -->
  <xsl:template match="tei:term[@type = ('auteur-acte', 'genreform')][normalize-space(.) != ''][ancestor::tei:div[@type = 'notice']]" priority="14">
    <button type="button" class="isd-terme" data-champ="{@type}" data-terme="{normalize-space(.)}"
            data-champ-libelle="{normalize-space(ancestor::tei:item[1]/preceding-sibling::tei:label[1])}"
            title="Notices de ce tome : {normalize-space(.)}">
      <dfn class="term {@type}"><xsl:apply-templates/></dfn>
    </button>
  </xsl:template>

  <!-- 2026-11-12 (Maxime) : « URL de cette page » = adresse absolue du site public, pas un chemin relatif. -->
  <xsl:variable name="isd-site" select="'https://elec.chartes.psl.eu'"/>

  <xsl:template name="isd-permalien">
    <xsl:param name="brut"/>
    <xsl:param name="secours"/>
    <xsl:variable name="chemin"
                  select="substring-before(concat(substring-after($brut, '/inventaire/'), '&gt;'), '&gt;')"/>
    <xsl:variable name="tome" select="substring-before($chemin, '/')"/>
    <xsl:variable name="unite" select="substring-after($chemin, '/')"/>
    <xsl:variable name="vol" select="concat('ISD-vol', substring-after($tome, 'tome'))"/>
    <xsl:choose>
      <xsl:when test="starts-with($tome, 'tome') and $unite != ''">
        <span class="isd-permalien">
          <xsl:text>&lt;</xsl:text>
          <xsl:value-of select="concat($isd-site, '/cartulaires/document/', $vol, '?refId=', $vol, '_', $unite)"/>
          <xsl:text>&gt;</xsl:text>
        </span>
      </xsl:when>
      <xsl:otherwise><xsl:apply-templates select="$secours"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'section']/tei:p[@rend = 'Numéros des notices']" priority="15"/>
  <!-- 2026-11-16 : la « Note de l'éditeur » d'une période (label puis p[@rend='note-editeur']) est un paragraphe, pas un
       champ : sans cela le modèle suivant affichait « note-editeur : » devant le texte (vu dans le PDF de la période). -->
  <xsl:template match="tei:div[@type = 'section']/tei:p[@rend = ('note-editeur', 'note-inventaire')]" priority="15">
    <p class="p noindent {@rend}"><xsl:apply-templates/></p>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'section']/tei:p[@rend]" priority="14">
    <p class="isd-section-info"><span class="isd-libelle"><xsl:value-of select="@rend"/><xsl:text> : </xsl:text></span>
      <xsl:choose>
        <xsl:when test="@rend = 'URL de cette page'">
          <xsl:call-template name="isd-permalien">
            <xsl:with-param name="brut" select="normalize-space(.)"/>
            <xsl:with-param name="secours" select="node()"/>
          </xsl:call-template>
        </xsl:when>
        <xsl:otherwise><xsl:apply-templates/></xsl:otherwise>
      </xsl:choose>
    </p>
  </xsl:template>

  <!-- Champs d'une période encodés en liste (label/item) et URL de l'ancien site encodée en ref : même rendu que p[@rend]. -->
  <xsl:template match="tei:div[@type = 'section']/tei:list[@type = 'gloss']" priority="15">
    <xsl:for-each select="tei:label">
      <p class="isd-section-info"><span class="isd-libelle"><xsl:value-of select="normalize-space(.)"/><xsl:text> : </xsl:text></span><xsl:apply-templates select="following-sibling::tei:item[1]/node()"/></p>
    </xsl:for-each>
  </xsl:template>
  <xsl:template match="tei:div[@type = 'section']/tei:p[not(@rend)][count(*) = 1][tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/inventaire/')]][normalize-space(.) = normalize-space(tei:ref)]" priority="15">
    <p class="isd-section-info"><span class="isd-libelle">URL de cette page : </span>
      <xsl:call-template name="isd-permalien">
        <xsl:with-param name="brut" select="concat('&lt;', normalize-space(.), '&gt;')"/>
        <xsl:with-param name="secours" select="node()"/>
      </xsl:call-template>
    </p>
  </xsl:template>

  <!-- Les rubriques d'une notice ne sont pas des entrées du sommaire : la notice y reste une feuille. -->
  <xsl:template match="tei:div[@type = 'notice']" mode="li" priority="20">
    <li><xsl:call-template name="a"/></li>
  </xsl:template>

  <xsl:template match="tei:graphic[starts-with(@url, 'legacy-source/assets/')]" priority="12">
    <img class="sd-graphic" loading="lazy" src="{$sd-images}assets/{substring-after(@url, 'legacy-source/assets/')}" alt="{normalize-space(@n)}"/>
  </xsl:template>

  <!-- Rôle (25/11) : saut de page de l'Inventaire général dont l'image est sur Nakala (@facs IIIF, @corresp = manifeste
       GitLab saint-denis-LL1189|1190|1191) : a.pb, dont dots-vue fait une vignette qui ouvre Mirador sur la vue. -->
  <xsl:template match="tei:pb[starts-with(@facs, 'https://')]" priority="21">
    <xsl:variable name="cote" select="replace(@corresp, '^.*saint-denis-LL(\d+)\.json$', 'LL $1')"/>
    <xsl:variable name="tome" select="if ($cote = 'LL 1189') then '1' else if ($cote = 'LL 1190') then '2' else '3'"/>
    <span class="sd-pb sd-pb-iiif">
      <span class="sd-folio-libelle"><xsl:value-of select="concat('Inventaire général, tome ', $tome, ' (', $cote, ')', if (normalize-space(@n) != '') then concat(', page ', normalize-space(@n)) else '')"/></span>
      <a class="pb" href="{@facs}" data-manifest="{@corresp}"/>
    </span>
  </xsl:template>

  <xsl:template match="tei:pb[@facs]" priority="20">
    <xsl:variable name="rel" select="substring-after(@facs, 'images/saint-denis/')"/>
    <xsl:variable name="fichier" select="tokenize($rel, '/')[last()]"/>
    <xsl:variable name="serie" select="substring-before($rel, concat('/', $fichier))"/>
    <xsl:variable name="tome" select="substring-after($serie, '/')"/>
    <xsl:variable name="ouvrage">
      <xsl:choose>
        <xsl:when test="starts-with($serie, 'cartulaireblanc/')">Cartulaire blanc</xsl:when>
        <xsl:when test="starts-with($serie, 'inventaire/')">Inventaire général</xsl:when>
        <xsl:otherwise/>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="cote">
      <xsl:choose>
        <xsl:when test="$serie = 'cartulaireblanc/tome1'">LL 1157</xsl:when>
        <xsl:when test="$serie = 'cartulaireblanc/tome2'">LL 1158</xsl:when>
        <xsl:when test="$serie = 'inventaire/tome1'">LL 1189</xsl:when>
        <xsl:when test="$serie = 'inventaire/tome2'">LL 1190</xsl:when>
        <xsl:when test="$serie = 'inventaire/tome3'">LL 1191</xsl:when>
        <xsl:otherwise/>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="libelle">
      <xsl:value-of select="$ouvrage"/>
      <xsl:if test="$tome != ''">
        <xsl:text>, tome </xsl:text>
        <xsl:value-of select="substring-after($tome, 'tome')"/>
      </xsl:if>
      <xsl:if test="$cote != ''">
        <xsl:text> (</xsl:text><xsl:value-of select="$cote"/><xsl:text>)</xsl:text>
      </xsl:if>
      <xsl:if test="normalize-space(@n) != ''">
        <xsl:text>, page </xsl:text>
        <xsl:value-of select="normalize-space(@n)"/>
      </xsl:if>
    </xsl:variable>
    <details class="sd-folio sd-pb">
      <summary>
        <span class="sd-folio-libelle">
          <xsl:value-of select="if (normalize-space($libelle) != '') then $libelle else $fichier"/>
        </span>
      </summary>
      <img class="sd-folio-img" loading="lazy" src="{$sd-images}{$serie}/{$fichier}"
           alt="{if (normalize-space($libelle) != '') then $libelle else $fichier}"/>
    </details>
  </xsl:template>





  <!-- 2026-11-02 : l'index des auteurs d'actes de l'Inventaire est une page à part entière (div
       index sœur de « Édition électronique »), une page par initiale (list[@type='index'] = unité
       citable `section` du refsDecl). Les initiales sont dans le sommaire de dots-vue, pas dans la
       page : la page de l'index porte son chapeau puis les listes de chaque initiale (dots-vue ne charge pas un niveau section
       imbriqué dans une section comme page à part : il le cherche dans la page parente). -->
  <xsl:template match="tei:div[@type = 'index'][starts-with(@xml:id, 'sd-index-auteurs-')]"
                priority="16">
    <section class="sd-index-auteurs" id="{@xml:id}">
      <p class="sd-index-auteurs-chapeau">
        <xsl:value-of select="count(tei:list/tei:item)"/>
        <xsl:text> termes, </xsl:text>
        <xsl:value-of select="count(tei:list/tei:item/tei:ptr)"/>
        <xsl:text> renvois. Index reconstitué depuis le texte encodé, en parité avec l’index publié par le site d’origine.</xsl:text>
      </p>
      <xsl:apply-templates select="tei:list"/>
    </section>
  </xsl:template>

  <xsl:template match="tei:list[@type = 'index'][starts-with(@xml:id, 'sd-index-auteurs-')]"
                priority="16">
    <div class="sd-index-groupe" id="{@xml:id}">
      <h2 class="head sd-index-initiale"><xsl:value-of select="tei:head[1]"/></h2>
      <ul class="sd-index-termes">
        <xsl:for-each select="tei:item">
          <li class="sd-index-terme">
            <details class="sd-index-details">
              <summary class="sd-index-sommaire">
                <span class="sd-index-libelle"><xsl:value-of select="tei:term"/></span>
                <span class="sd-index-nb"><xsl:value-of select="@n"/></span>
              </summary>
              <div class="sd-index-renvois">
                <xsl:for-each select="tei:ptr">
                  <xsl:call-template name="sd-index-renvoi"/>
                </xsl:for-each>
              </div>
            </details>
          </li>
        </xsl:for-each>
      </ul>
    </div>
  </xsl:template>

  <xsl:template match="tei:div[@type = 'index'][starts-with(@xml:id, 'sd-index-auteurs-')]"
                mode="li" priority="16"/>

  <xsl:template match="tei:div[@type = 'page']
                              [@xml:id = 'sd-les-textes--cartulaire-blanc--parcourir'
                               or @xml:id = 'sd-les-textes--inventaire--parcourir']"
                priority="16">
    <article class="sd-static-page sd-page-parcourir" id="{@xml:id}">
      <xsl:if test="@corresp">
        <xsl:attribute name="data-legacy-source"><xsl:value-of select="@corresp"/></xsl:attribute>
      </xsl:if>
      <!-- titre de la page : déjà dans le sommaire de dots-vue, non répété ici -->
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </article>
  </xsl:template>

  <!-- ==== 4. MÉCANISMES COMMUNS : tableau filtrable (tf-*), liens vers l'ancien site (D5), liens internes entre fragments ==== -->


  <xsl:template match="tei:ref[contains(@target, 'images/cartulaireblanc/') or contains(@target, 'images/inventaire/')][contains(@target, 'ns=')]" priority="13">
    <xsl:variable name="serie" select="substring-before(substring-after(@target, 'images/'), '/voir.html')"/>
    <xsl:variable name="fichier" select="normalize-space(substring-after(@target, 'ns='))"/>
    <xsl:variable name="libelle" select="if (normalize-space(.) != '') then normalize-space(.) else normalize-space(@n)"/>
    <details class="sd-folio">
      <summary>
        <span class="sd-folio-libelle">
          <xsl:apply-templates/>
          <xsl:if test="not(node())"><xsl:value-of select="$fichier"/></xsl:if>
        </span>
      </summary>
      <img class="sd-folio-img" loading="lazy" src="{$sd-images}{$serie}/{$fichier}"
           alt="{if ($libelle != '') then $libelle else $fichier}"/>
    </details>
  </xsl:template>








  <!-- 24/11 : page de l'Inventaire général (LL 1189-1191) dans la visionneuse des Archives nationales (image exacte) ;
       remplace l'image de l'ancien site (voir.html?ns=inventairejpg_N, même numérisation). Nouvel onglet. -->
  <!-- Rôle (25/11) : renvoi vers une image Nakala du dépôt Saint-Denis (nkl.9b4el93a). Inventaire général
       (LL 1189-1191, ex-liens SIV) : lien vers l'image, nouvel onglet ; Cartulaire blanc (LL 1157-1158,
       ex-voir.html?ns=) : folio dépliable avec l'image IIIF. -->
  <xsl:template match="tei:ref[starts-with(@target, 'https://api.nakala.fr/iiif/')]" priority="18">
    <xsl:choose>
      <!-- 2026-12-01 (Maxime : « remettre le lien Archives nationales ») : la page de l'Inventaire s'ouvre de nouveau dans
           la visionneuse des AN (page exacte, comme le 24/11) ; l'image Nakala reste celle de la vignette dots-vue. -->
      <xsl:when test="key('isd-an', @target, $isd-an)">
        <a class="lien-archives-nationales" href="{key('isd-an', @target, $isd-an)[1]/@an}" target="_blank" rel="noopener" title="Voir aux Archives nationales"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="some $d in ('nkl.3071p6i6', 'nkl.e8ead29u', 'nkl.27fah120') satisfies contains(@target, $d)">
        <a class="lien-archives-nationales lien-nakala" href="{@target}" target="_blank" rel="noopener" title="Voir l'image"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="contains(@target, 'nkl.baff6mk9') or contains(@target, 'nkl.76dcd10a')">
        <xsl:variable name="tome" select="if (contains(@target, 'nkl.76dcd10a')) then '2' else '1'"/>
        <a class="sd-internal" href="{$sd-vers-sd}cartulaire-blanc-images?refId=sd-les-images--images-cb--tome{$tome}"
           title="Consulter le Cartulaire blanc, tome {$tome} (Archives nationales, LL {if ($tome = '1') then '1157' else '1158'})"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise>
        <a class="lien-nakala" href="{@target}" target="_blank" rel="noopener" title="Voir l'image"><xsl:apply-templates/></a>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:ref[@type = 'archives-nationales'][starts-with(@target, 'https://')]" priority="17">
    <a class="lien-archives-nationales" href="{@target}" target="_blank" rel="noopener" title="Voir aux Archives nationales"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- Visionneuse de série de l'ancien site (…/images/inventaire/tomeN/voir.html, …/images/cartulaireblanc/…/voir.html) :
       lien vers l'édition correspondante dans dots-vue (les images s'y déplient depuis les renvois). -->
  <xsl:template match="tei:ref[contains(@target, 'images/inventaire/tome')][contains(@target, '/voir.html')][not(contains(@target, 'ns='))]"
                priority="16">
    <a class="sd-internal sd-site-page"
       href="{$sd-vers-isd}ISD-vol{substring(substring-before(substring-after(@target, 'images/inventaire/tome'), '/voir.html'), 1, 1)}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')][ends-with(lower-case(@target), '.zip')]"
                priority="16">
    <a class="sd-telechargement"
       href="../../images/saint-denis/telechargements/{tokenize(@target, '/')[last()]}"
       target="_blank" rel="noopener">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')][contains(@target, 'recherche-avancee.html')]"
                priority="16">
    <a class="sd-recherche-locale" href="../search" title="Recherche dans la collection Saint-Denis.">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <xsl:template
      match="tei:ref[starts-with(@target, '#')][contains(@target, '-acte')][not(@type='note')]"
      priority="12">
    <xsl:variable name="id0" select="substring-after(@target, '#')"/>
    <xsl:variable name="id">
      <xsl:choose>
        <xsl:when test="contains($sd-renvois-corriges, concat(' ', $id0, '='))">
          <xsl:value-of select="substring-before(substring-after($sd-renvois-corriges, concat(' ', $id0, '=')), ' ')"/>
        </xsl:when>
        <xsl:otherwise><xsl:value-of select="$id0"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="chap" select="substring-before($id, '-acte')"/>
    <xsl:variable name="num" select="substring-after($id, '-acte')"/>
    <xsl:choose>
      <xsl:when test="
        contains($sd-chapitres, concat(' ', $chap, ' '))
        and $num != ''
        and translate(substring($num, 1, 1), '0123456789', '') = ''
        and (
          translate($num, '0123456789', '') = ''
          or (
            string-length(translate($num, '0123456789', '')) = 1
            and translate(
              substring($num, string-length($num)),
              'abcdefghijklmnopqrstuvwxyz',
              ''
            ) = ''
          )
        )
      ">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$chap}?refId={$id}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-imports/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>




  <xsl:template match="tei:ref[starts-with(@target, 'http://saint-denis.enc.sorbonne.fr/cartulaire/tome1/')]" priority="11">
    <xsl:variable name="path" select="substring-after(@target, 'http://saint-denis.enc.sorbonne.fr/cartulaire/tome1/')"/>
    <xsl:variable name="chap" select="substring-before(concat($path, '/'), '/')"/>
    <xsl:variable name="rest" select="translate(substring-after($path, '/'), '/', '')"/>
    <xsl:variable name="num" select="substring-after($rest, 'acte')"/>
    <xsl:choose>
      <xsl:when test="contains($sd-chapitres, concat(' ', $chap, ' ')) and $rest = ''">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$chap}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="contains($sd-chapitres, concat(' ', $chap, ' ')) and starts-with($rest, 'acte') and $num != '' and translate(substring($num, 1, 1), '0123456789', '') = ''
                      and (translate($num, '0123456789', '') = ''
                           or (string-length(translate($num, '0123456789', '')) = 1
                               and translate(substring($num, string-length($num)), 'abcdefghijklmnopqrstuvwxyz', '') = ''))">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$chap}?refId={$chap}-{$rest}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise><xsl:apply-imports/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://saint-denis.enc.sorbonne.fr/']" priority="14">
    <a class="idno d5-local" href="../../cartulaires/"><xsl:apply-templates/></a>
  </xsl:template>









  <xsl:template match="tei:ref[not(@type = 'note')][starts-with(@target, '#sd-')][not(key('id', substring-after(@target, '#')))]" priority="14">
    <xsl:variable name="id" select="substring-after(@target, '#')"/>
    <!-- 2026-10-19 : les pages consacrées au Cartulaire blanc sont passées dans la ressource
         cartulaire-blanc du projet cartulaires (une page = une partie) : page cible = la page dont
         l'identifiant est le plus long préfixe de la cible. -->
    <!-- 2026-11-12 (plan d'Olivier Canteaut) : ces pages sont réparties en quatre ressources : cartulaire-blanc
         (introduction en tête, présentations, table des chapitres), cartulaire-blanc-actes (liste cumulative, dans
         la sous-collection cartulaire-blanc-edition avec les chapitres), cartulaire-blanc-images (une page par tome),
         cartulaire-blanc-index (recherche, choix d'indexation, index des auteurs). « Parcourir » (Édition électronique)
         n'existe plus : renvoi à la sous-collection. -->
    <xsl:variable name="cb-pages" select="('sd-les-textes--cartulaire-blanc--introduction', 'sd-les-textes--cartulaire-blanc--presentation', 'sd-les-textes--cartulaire-blanc--parcourir', 'sd-les-textes--cartulaire-blanc--parcourir--table-des-chapitres', 'sd-les-textes--cartulaire-blanc--parcourir--table-des-actes', 'sd-recherche-cartulaire', 'sd-le-projet--aspects-scientifiques--auteurs-actes-principales-entrees', 'sd-les-images--images-cb', 'sd-les-images--images-cb--tome1', 'sd-les-images--images-cb--tome2', 'sd-scientifique-cartulaire', 'sd-index-auteurs-cartulaire')"/>
    <xsl:variable name="cb-page" select="if ($id = 'sd-cartulaire-blanc') then $cb-pages[1]
        else if (starts-with($id, 'sd-index-auteurs-cartulaire')) then $cb-pages[12]
        else if (starts-with($id, 'sd-le-projet--aspects-scientifiques--cartulaire-blanc') and $id != 'sd-le-projet--aspects-scientifiques--cartulaire-blanc--etat-d-avancement') then $cb-pages[11]
        else $cb-pages[$id = . or starts-with($id, concat(., '--'))][last()]"/>  <!-- liste rangée du plus court au plus long préfixe -->
    <xsl:variable name="cb-res" select="if ($cb-page = $cb-pages[5]) then 'cartulaire-blanc-actes'
        else if (starts-with($cb-page, 'sd-les-images--images-cb')) then 'cartulaire-blanc-images'
        else if ($cb-page = $cb-pages[position() = (6, 7, 12)]) then 'cartulaire-blanc-index'
        else 'cartulaire-blanc'"/>
    <!-- 2026-11-24 : pages de l'Inventaire général, passées dans les cartulaires (sous-collection inventaire-general) :
         inventaire-introduction (introduction en tête, présentation, édition électronique), inventaire-images,
         inventaire-index (index des auteurs d'actes). Même règle que ci-dessus : page = plus long préfixe de la cible. -->
    <xsl:variable name="ig-pages" select="('sd-les-textes--inventaire--introduction', 'sd-les-textes--inventaire--presentation', 'sd-les-textes--inventaire--parcourir', 'sd-les-images--images-ig', 'sd-index-auteurs-inventaire', 'sd-scientifique-inventaire', 'sd-informatique-inventaire')"/>
    <xsl:variable name="ig-page" select="if ($id = 'sd-inventaire-general') then $ig-pages[1]
        else if (starts-with($id, 'sd-index-auteurs-inventaire')) then $ig-pages[5]
        else if (starts-with($id, 'sd-le-projet--aspects-scientifiques--inventaire')) then $ig-pages[6]
        else if (starts-with($id, 'sd-le-projet--aspects-informatiques--inventaire') and $id != 'sd-le-projet--aspects-informatiques--inventaire--encodage-des-enrichissements-editoriaux') then $ig-pages[7]
        else $ig-pages[$id = . or starts-with($id, concat(., '--'))][last()]"/>
    <xsl:variable name="ig-res" select="if ($ig-page = $ig-pages[4]) then 'inventaire-images'
        else if ($ig-page = $ig-pages[5]) then 'inventaire-index'
        else 'inventaire-introduction'"/>
    <xsl:variable name="rub">
      <xsl:choose>
        <xsl:when test="$id = 'sd-les-images--accueil'
                     or $id = 'sd-le-projet--feuille-de-route'
                     or $id = 'sd-le-projet--mentions-legales'
                     or $id = 'sd-le-projet--aspects-scientifiques--cartulaire-blanc--etat-d-avancement'
                     or $id = 'sd-le-projet--aspects-informatiques--generalites--caracteristiques-de-l-application'
                     or $id = 'sd-le-projet--aspects-informatiques--generalites--format-d-affichage-des-documents'
                     or $id = 'sd-le-projet--aspects-informatiques--cartulaire-blanc-projet-inf'
                     or $id = 'sd-le-projet--aspects-informatiques--inventaire--encodage-des-enrichissements-editoriaux'"/>
        <xsl:when test="$id = 'sd-les-textes--accueil' or starts-with($id, 'sd-les-textes--accueil--')">sd-les-textes--accueil</xsl:when>
        <xsl:when test="$id = 'sd-actes-haut-moyen-age' or starts-with($id, 'sd-les-textes--actes-du-haut-moyen-age')">sd-actes-haut-moyen-age</xsl:when>
        <xsl:when test="$id = 'sd-cartulaire-blanc'
                     or starts-with($id, 'sd-les-textes--cartulaire-blanc')
                     or starts-with($id, 'sd-recherche-cartulaire')
                     or starts-with($id, 'sd-les-images--images-cb')
                     or starts-with($id, 'sd-le-projet--aspects-scientifiques--auteurs-actes-principales-entrees')">sd-cartulaire-blanc</xsl:when>
        <xsl:when test="$id = 'sd-inventaire-general'
                     or starts-with($id, 'sd-les-textes--inventaire')
                     or starts-with($id, 'sd-les-images--images-ig')">sd-inventaire-general</xsl:when>
        <xsl:when test="$id = 'sd-le-projet'
                     or starts-with($id, 'sd-le-projet--')
                     or $id = 'sd-aspects-scientifiques' or $id = 'sd-scientifique-cartulaire' or $id = 'sd-scientifique-inventaire'
                     or $id = 'sd-aspects-informatiques' or $id = 'sd-informatique-generalites' or $id = 'sd-informatique-inventaire'">sd-le-projet</xsl:when>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$cb-page = $cb-pages[3]">
        <a class="sd-internal sd-site-page" href="../../cartulaire-blanc-edition">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:when test="exists($cb-page)">
        <a class="sd-internal sd-site-page" href="{$sd-vers-chapitres}{$cb-res}?refId={$cb-page}{if ($id != $cb-page) then concat('#', $id) else ''}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:when test="exists($ig-page)">
        <a class="sd-internal sd-site-page" href="{$sd-vers-chapitres}{$ig-res}?refId={$ig-page}{if ($id != $ig-page) then concat('#', $id) else ''}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:when test="$rub = 'sd-actes-haut-moyen-age'">
        <a class="sd-internal sd-site-page" href="{$sd-vers-sd}actes-haut-moyen-age?refId={$rub}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:when test="$rub != '' and $rub != $id">
        <a class="sd-internal sd-site-page" href="{$sd-vers-sd}saint-denis-site?refId={$rub}#{$id}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:when test="$rub != ''">
        <a class="sd-internal sd-site-page" href="{$sd-vers-sd}saint-denis-site?refId={$rub}">
          <xsl:apply-templates/>
        </a>
      </xsl:when>
      <xsl:otherwise><xsl:apply-imports/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/inventaire/tome')]" priority="14">
    <xsl:variable name="apres" select="substring-after(@target, '/inventaire/tome')"/>
    <xsl:variable name="tome" select="substring-before($apres, '/')"/>
    <xsl:variable name="notice" select="substring-after($apres, '/')"/>
    <xsl:choose>
      <xsl:when test="$tome != '' and starts-with($notice, 'notice')">
        <a class="sd-inventaire sd-inventaire-url" href="{$sd-vers-isd}ISD-vol{$tome}?refId=ISD-vol{$tome}_{$notice}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="$tome != '' and normalize-space($notice) = ''">
        <a class="sd-inventaire sd-inventaire-tome" href="{$sd-vers-isd}ISD-vol{$tome}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise>
        <a class="sd-legacy-inventaire" href="{@target}" target="_blank" rel="noopener"><xsl:apply-templates/></a>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="sd-index-renvoi">
    <xsl:variable name="file" select="substring-before(@target, '.xml')"/>
    <xsl:variable name="frag" select="substring-after(@target, '#')"/>
    <xsl:choose>
      <xsl:when test="starts-with($file, 'ISD-vol')">
        <a class="sd-inventaire sd-index-renvoi"
           href="{$sd-vers-isd}{$file}?refId={$file}_{$frag}">
          <xsl:value-of select="@n"/>
        </a>
      </xsl:when>
      <xsl:otherwise>
        <a class="sd-internal sd-index-renvoi"
           href="{$sd-vers-chapitres}{$file}?refId={$frag}">
          <xsl:value-of select="@n"/>
        </a>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')]
                              [contains(@target, 'navindex.html')]"
                priority="18">
    <xsl:variable name="cle">
      <xsl:choose>
        <xsl:when test="contains(@target, 'base=ead')">inventaire</xsl:when>
        <xsl:otherwise>cartulaire</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <a class="sd-internal sd-index-ancre"
       href="{if ($cle = 'inventaire') then concat($sd-vers-chapitres, 'inventaire-index?refId=sd-index-auteurs-inventaire') else concat('#sd-index-auteurs-', $cle)}"
       title="Index reconstitué depuis le texte encodé.">
      <xsl:apply-templates/>
    </a>
  </xsl:template>
</xsl:transform>
