<?xml version="1.0" encoding="UTF-8"?>
<xsl:transform version="1.1"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns="http://www.w3.org/1999/xhtml"
  xmlns:tei="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="tei">
  <!-- ==== 0. DÉCLARATIONS : imports, sortie, paramètres, variables, clés, fonctions ==== -->

  <!-- Inventaire général des chartes de Saint-Denis (ISD-vol1 à ISD-vol3) : surcharge de hteiml appelée par cartulaires.xsl
       via transform(). Version 1.1 : comparaisons chaîne/nombre de hteiml. -->
  <xsl:import href="../../renderers/hteiml/xsl/tei2html.xsl"/>

  <!-- Liens relatifs à /<projet>/document/<ressource> (marchent sous /elec/ comme en local). -->
  <xsl:variable name="sd-vers-chapitres" select="'../../cartulaires/document/'"/>
  <xsl:variable name="sd-vers-sd" select="'../../cartulaires/document/'"/>
  <xsl:variable name="sd-vers-isd" select="'../../cartulaires/document/'"/>

  <xsl:output indent="no"/>

  <xsl:variable name="sd-images" select="'../../images/saint-denis/'"/>
  <xsl:variable name="sd-chapitres" select="' beaurain dugny pierrefitte rueil saint-martin tremblay ully '"/>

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

  <xsl:template match="tei:div[@type = 'notice']" priority="14">
    <article class="isd-notice" id="{@xml:id}" data-pdf="">
      <!-- Tête de notice : « Édition de l'acte » (voir isd-acte-liens) ; les exports EAD et PDF sont dans le panneau « Notice »
           de dots-vue (cartulaires.customJs.js, bloc 4). -->
      <xsl:call-template name="isd-acte-liens"><xsl:with-param name="forme" select="'tete'"/></xsl:call-template>
      <h3 class="isd-notice-head"><xsl:apply-templates select="tei:head[1]/node()"/></h3>
      <!-- Vignette de la première page de la notice, tirée du lien « Édition réalisée d'après … pages N » (image Nakala du tome),
           quand la notice n'a pas de pb ; rendue par le modèle tei:pb ci-dessous avec le manifeste du tome. -->
      <xsl:if test="not(tei:pb)">
        <xsl:variable name="ref" select="(tei:list[@type = 'gloss']/tei:item[starts-with(normalize-space(preceding-sibling::tei:label[1]), 'Édition réalisée')]
            //tei:ref[matches(string((@facs, @target)[1]), 'nkl\.(3071p6i6|e8ead29u|27fah120)/')])[1]"/>
        <xsl:if test="$ref">
          <xsl:variable name="image" select="string(($ref/@facs, $ref/@target)[1])"/>
          <xsl:variable name="ll" select="if (contains($image, '3071p6i6')) then '1189' else if (contains($image, 'e8ead29u')) then '1190' else '1191'"/>
          <xsl:variable name="pb" as="element()">
            <tei:pb n="{normalize-space($ref)}" facs="{$image}"
                    corresp="https://cartulaires-2fe77c.gitpages.huma-num.fr/manifests/saint-denis-LL{$ll}.json"/>
          </xsl:variable>
          <xsl:apply-templates select="$pb"/>
        </xsl:if>
      </xsl:if>
      <xsl:apply-templates select="node() except tei:head[1]"/>
      <xsl:call-template name="isd-pied-notes"/>
    </article>
  </xsl:template>

  <!-- Renvois de l'Inventaire d'une notice à une autre. -->
  <xsl:template match="tei:ref[contains(@target, 'ead.html?')][contains(@target, 'c=ISD-vol')]" priority="17">
    <!-- ead.html?c=ISD-vol1_notice139 (même tome) ou ead.html?id=ISD-vol1&c=ISD-vol1_notice635 (autre tome) -->
    <xsl:variable name="id" select="substring-before(concat(substring-after(@target, 'c=ISD-vol'), '&amp;'), '&amp;')"/>
    <a class="sd-internal" href="{$sd-vers-isd}ISD-vol{substring-before($id, '_')}?refId=ISD-vol{$id}"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- « Indiqué : Sonzogni, n° 22 » → acte du catalogue de Sonzogni (sonzogni.xml#sonzogni_022). -->
  <xsl:template match="tei:ref[starts-with(@target, 'sonzogni.xml#')]" priority="17">
    <a class="sd-internal" href="{$sd-vers-sd}sonzogni?refId={substring-after(@target, '#')}"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- Références données par l'Inventaire général : les pages citées portent un <ref> vers l'image de la page
       (Cartulaire blanc, Doublet, Mabillon) ; rendu en image dépliable. -->
  <xsl:template match="tei:ref[starts-with(@target, 'https://iiif.archive.org/')]" priority="18">
    <details class="sd-folio">
      <summary><span class="sd-folio-libelle"><xsl:apply-templates/></span></summary>
      <img class="sd-folio-img" loading="lazy" src="{@target}" alt="{normalize-space(..)}"/>
    </details>
  </xsl:template>

  <!-- Un <details> ne peut pas vivre dans un <p> HTML : le paragraphe qui porte une image dépliable sort en div.p. -->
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

  <!-- Notes de l'Inventaire : appel en exposant, corps au bas de la notice ; lettres dans p.apparatus, chiffres en aside.note.
       Identifiant : notice + -ms- ou -n- + rang. -->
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
      <!-- Liens vers l'image et l'édition de l'acte dans les métadonnées de la notice ; les exports EAD et PDF
           sont posés dans le panneau « Notice » par cartulaires.customJs.js (bloc 4). -->
      <!-- Lien au Cartulaire blanc (édition de l'acte ou tome de la copie), dernière ligne ; voir isd-acte-liens. -->
      <xsl:for-each select="ancestor::tei:div[@type = 'notice'][1][current() is (.//tei:list[@type = 'gloss'])[1]]">
        <xsl:call-template name="isd-acte-liens"><xsl:with-param name="forme" select="'dl'"/></xsl:call-template>
      </xsl:for-each>
    </dl>
  </xsl:template>

  <!-- « Édition de l'acte » = acte(s) édité(s) du Cartulaire blanc ; « Image de l'acte » = première page de la copie.
       Forme 'tete' : liens en tête de notice ; 'dl' : lignes dt/dd des métadonnées. Contexte : la notice. -->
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
      <!-- Acte édité que la notice ne signale pas : n° 956 = Beaurain 87. -->
      <xsl:if test="@xml:id = 'ISD-vol1_notice956' and not($cb//tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/cartulaire/tome')])">
        <a class="sd-internal isd-lien-edition" href="{$sd-vers-sd}beaurain?refId=beaurain-acte87" title="Édition de l'acte : Beaurain 87">Beaurain 87</a>
      </xsl:if>
    </xsl:variable>
    <xsl:choose>
      <!-- Lien au Cartulaire blanc dans les métadonnées : acte édité → « Édition de l'acte » ; acte seulement copié →
           « Cartulaire blanc », le(s) tome(s) qui porte(nt) la copie, avec toutes les pages citées. -->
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

  <!-- Rubrique « Correspondance avec le cartulaire blanc » : pas rendue, ses renvois sont dans les métadonnées (isd-acte-liens). -->
  <xsl:template match="tei:div[@type = 'notice']//tei:div[@type = 'related-material'][contains(lower-case(tei:head[1]), 'cartulaire blanc')]" priority="30"/>
  <xsl:template match="tei:div[@type = 'notice']//tei:p[contains(., 'existe déjà sous le')]
                       [.//tei:ref[contains(@target, 'saint-denis.enc.sorbonne.fr/cartulaire/tome')]]" priority="30"/>

  <!-- Terme de notice (type d'auteur d'acte, type de document) : bouton qui porte le champ et le terme ; la liste des notices
       du tome qui le portent est construite au clic par cartulaires.customJs.js (bloc 3). -->
  <xsl:template match="tei:term[@type = ('auteur-acte', 'genreform')][normalize-space(.) != ''][ancestor::tei:div[@type = 'notice']]" priority="14">
    <button type="button" class="isd-terme" data-champ="{@type}" data-terme="{normalize-space(.)}"
            data-champ-libelle="{normalize-space(ancestor::tei:item[1]/preceding-sibling::tei:label[1])}"
            title="Notices de ce tome : {normalize-space(.)}">
      <dfn class="term {@type}"><xsl:apply-templates/></dfn>
    </button>
  </xsl:template>

  <!-- « URL de cette page » = adresse absolue du site public. -->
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

  <!-- « Note de l'éditeur » d'une période (label puis p[@rend='note-editeur']) : un paragraphe, pas un champ. -->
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

  <!-- Rôle : saut de page de l'Inventaire général dont l'image est sur Nakala (@facs IIIF, @corresp = manifeste) :
       a.pb, dont dots-vue fait une vignette qui ouvre Mirador sur la vue. -->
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





  <!-- ==== 4. MÉCANISMES COMMUNS : liens internes entre fragments et images ==== -->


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








  <!-- Page de l'Inventaire général (LL 1189-1191) dans la visionneuse des Archives nationales. Nouvel onglet. -->
  <!-- Rôle : renvoi vers une image Nakala du dépôt Saint-Denis. Inventaire général : lien vers l'image, nouvel onglet ;
       Cartulaire blanc : folio dépliable avec l'image IIIF. -->
  <xsl:template match="tei:ref[starts-with(@target, 'https://api.nakala.fr/iiif/')]" priority="18">
    <xsl:choose>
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
</xsl:transform>
