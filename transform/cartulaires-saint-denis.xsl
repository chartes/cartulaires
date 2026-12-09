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
  <!-- 2026-10-28 : tableau triable et filtrable (table des actes du Cartulaire blanc) -->
  <xsl:import href="tableau-filtrable.xsl"/>

  <xsl:variable name="elec-base" select="'/elec'"/>

  <xsl:variable name="sd-fichiers" select="$elec-base"/>

  <!-- 2026-10-19 : les sept chapitres du Cartulaire blanc sont servis par le projet cartulaires,
       l'Inventaire général (ISD-vol1-3) et les pages du site par le projet saint-denis. Liens
       relatifs à /elec/<projet>/document/<ressource>, justes depuis l'un et l'autre projet. -->
  <xsl:variable name="sd-vers-chapitres" select="'../../cartulaires/document/'"/>
  <!-- 2026-11-24 : les pages du site (saint-denis-site) sont elles aussi passées dans les cartulaires : le projet
       saint-denis est vide. -->
  <xsl:variable name="sd-vers-sd" select="'../../cartulaires/document/'"/>
  <!-- 2026-11-24 : l'Inventaire général (ISD-vol1-3, avec son introduction, ses images et son index des auteurs)
       quitte le projet saint-denis pour la collection « Chartes médiévales de l'abbaye de Saint-Denis » des
       cartulaires, à côté du Cartulaire blanc. -->
  <xsl:variable name="sd-vers-isd" select="'../../cartulaires/document/'"/>

  <xsl:template match="tei:div[@type = 'ecarte'][@rend = 'hors-sommaire']" priority="30"/>

  <xsl:output indent="no"/>

  <xsl:key name="sd-note-by-id" match="tei:note[@xml:id]" use="@xml:id"/>

  <xsl:key name="sd-ref-by-target" match="tei:ref[@type='note'][@target]" use="substring-after(@target, '#')"/>

  <xsl:variable name="sd-images" select="'../../images/saint-denis/'"/>

  <xsl:variable name="sd-chap-motif"
                select="'Beaurain|Dugny|Pierrefitte|Rueil|Saint-Martin|Tremblay|Ully'"/>

  <xsl:variable name="sd-ig-motif"
                select="'Inv\.[\s&#160;]*gén\.[\s&#160;]*(III|II|I)[\s&#160;]*,[\s&#160;]*(p\.[\s&#160;]*\d+(-\d+)?[\s&#160;]*,[\s&#160;]*)?n[\s&#160;]*[°o][\s&#160;]*(\d+)'"/>

  <xsl:variable name="sd-ig-lacunes" select="' 1-76 1-799 2-1579 2-2835 3-3201 '"/>

  <xsl:variable name="sd-chapitres" select="' beaurain dugny pierrefitte rueil saint-martin tremblay ully '"/>

  <xsl:variable name="sd-renvois-corriges" select="' rueil-acte101=rueil-acte44 rueil-acte103=rueil-acte46 rueil-acte108=rueil-acte51 rueil-acte110=rueil-acte53 rueil-acte111=rueil-acte54 rueil-acte112=rueil-acte55 rueil-acte115=rueil-acte58 rueil-acte117=rueil-acte60 rueil-acte120=rueil-acte63 rueil-acte121=rueil-acte64 rueil-acte122=rueil-acte65 rueil-acte123=rueil-acte66 rueil-acte125=rueil-acte68 rueil-acte127=rueil-acte70 rueil-acte71=rueil-acte16a rueil-acte73=rueil-acte17 rueil-acte76=rueil-acte20 rueil-acte77=rueil-acte21 rueil-acte79=rueil-acte23 rueil-acte84=rueil-acte28a rueil-acte85=rueil-acte28b rueil-acte88=rueil-acte31 rueil-acte90=rueil-acte33 rueil-acte94=rueil-acte37 rueil-acte96=rueil-acte39 rueil-acte97=rueil-acte40 rueil-acte98=rueil-acte41 ully-acte140=ully-acte40 '"/>

  <!-- ==== 1. HISTORIQUE : surcharge reprise de la feuille de l'ÉLEC (rendu du texte de l'édition) ==== -->

  <!-- Structure d'un acte, comme Pleade : en-tête (titre, date, analyse), puis tradition,
       commentaire et transcription, séparés par un filet. -->
  <!-- 2026-10-19 (cartulaires seulement, écart à saint-denis.xsl) : en-tête de l'acte présenté comme les
       autres cartulaires : <header class="front"> (cadre de hteiml) qui réunit n°, date, analyse ET tableau
       de la tradition, celui-ci n'étant plus répété dans le corps. -->
  <!-- Rôle : En-tête de l'acte : <header class="front"> (cadre des autres cartulaires) avec n°, date, analyse, puis le tableau de la tradition. -->
  <xsl:template match="tei:text/tei:front" priority="12">
    <header class="front">
      <xsl:apply-templates/>
      <xsl:apply-templates select="../tei:body/tei:div[@type = 'tradition']" mode="sd-entete"/>
    </header>
  </xsl:template>
  <!-- Rôle : Tradition reprise dans l'en-tête (appelée par le modèle précédent) : div.tei-tradition. -->
  <xsl:template match="tei:div[@type = 'tradition']" mode="sd-entete">
    <div class="tei-tradition">
      <xsl:if test="@xml:lang"><xsl:attribute name="lang" select="@xml:lang"/></xsl:if>
      <xsl:apply-templates/>
    </div>
  </xsl:template>
  <!-- Rôle : Tradition du corps : rien, elle est déjà affichée dans l'en-tête. -->
  <xsl:template match="tei:body/tei:div[@type = 'tradition'][../../tei:front]" priority="13"/>

  <!-- Sigle d'un témoin (A, B, a…) : en italique chez Pleade. -->
  <!-- Rôle : Sigle d'un témoin (A, B, a…) : span.tei-label, en italique comme sur l'ancien site. -->
  <xsl:template match="tei:witness/tei:label" priority="12">
    <span class="tei-label"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- Citations des anciens inventaires et rubriques : entre guillemets, comme Pleade. -->
  <!-- Rôle : Citation d'un ancien inventaire ou d'une rubrique (quote summary/rubric) : entre guillemets français. -->
  <xsl:template match="tei:quote[@type = ('summary', 'rubric')]" priority="12">
    <span class="quote-{@type}">«&#160;<xsl:apply-templates/>&#160;»</span>
  </xsl:template>

  <!-- ==== 2. BLOCS HTEIML GÉNÉRIQUES : enveloppe dts:wrapper, notes, apparat critique, bibliographie (listBibl) ==== -->

  <!-- Rôle : Apparat : lemme puis lettre d'appel (classe app-ref). hteiml donne le même affichage mais met le même id sur le span et l'appel (id en double) : gardé. -->
  <xsl:template match="tei:app" priority="12">
    <span class="app">
      <xsl:apply-templates select="tei:lem"/>
      <xsl:call-template name="noteref">
        <xsl:with-param name="class">noteref app-ref</xsl:with-param>
      </xsl:call-template>
    </span>
  </xsl:template>

  <!-- Rôle : Lemme : espace insécable avant lui quand il le faut (pas après une apostrophe ni un blanc) ; lemme qui n'est qu'un blanc du manuscrit classé lem-blanc. -->
  <xsl:template match="tei:lem">
    <xsl:variable name="prev" select="normalize-space(../preceding-sibling::node()[1])"/>
    <xsl:variable name="prevnode" select="../preceding-sibling::node()[not(self::comment())][1]"/>
    <xsl:if test="translate(substring($prev, string-length($prev)), concat($apos, '’'), '') != ''
                  and not($prevnode/self::text() and matches(string($prevnode), '[\s&#160;]$'))">
      <xsl:text>&#160;</xsl:text>
    </xsl:if>
    <span>
      <xsl:call-template name="atts"/>
      <!-- 2026-10-19 (cartulaires) : lemme qui n'est qu'un blanc du manuscrit (<lem><space/></lem>, Dugny 13) :
           classe lem-blanc, que la CSS cache dans l'apparat du pied de page (sinon « ] » isolé). -->
      <xsl:if test="not(normalize-space(.)) and tei:space"><xsl:attribute name="class" select="'lem lem-blanc'"/></xsl:if>
      <xsl:apply-templates/>
    </span>
  </xsl:template>

  <!-- Rôle : sic/corr dans un lemme : on montre la leçon fautive (em.sic), comme l'édition. -->
  <xsl:template match="tei:lem//tei:choice[tei:sic][tei:corr]" priority="12">
    <em class="sic"><xsl:apply-templates select="tei:sic/node()"/></em>
  </xsl:template>

  <!-- Rôle : Tradition à plusieurs listes de témoins : enveloppe div.tei-tradition. -->
  <xsl:template match="tei:div[@type='tradition']/tei:listWit[tei:listWit]" priority="12">
    <div class="tei-tradition"><xsl:apply-templates select="tei:listWit"/></div>
  </xsl:template>

  <!-- Rôle : Une liste de témoins (originaux, copies, éditions, indiqué) : libellé « Originaux : »…, témoins séparés par « — » ; « Indiqué » en bloc à part. -->
  <xsl:template match="tei:div[@type='tradition']/tei:listWit/tei:listWit" priority="12">
    <xsl:variable name="id" select="concat(@xml:id, '#')"/>
    <xsl:variable name="type">
      <xsl:choose>
        <xsl:when test="contains($id, '-originaux#')">orig</xsl:when>
        <xsl:when test="contains($id, '-copies#')">cop</xsl:when>
        <xsl:when test="contains($id, '-editions#')">edi</xsl:when>
        <xsl:when test="contains($id, '-indiqué#')">ind</xsl:when>
        <xsl:otherwise>autre</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="label">
      <xsl:choose>
        <xsl:when test="$type = 'orig'">Originaux</xsl:when>
        <xsl:when test="$type = 'cop'">Copies</xsl:when>
        <xsl:when test="$type = 'edi'">Éditions</xsl:when>
        <xsl:when test="$type = 'ind'">Indiqué</xsl:when>
        <xsl:otherwise><xsl:value-of select="normalize-space(tei:head)"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="witnesses">
      <xsl:for-each select="tei:witness">
        <xsl:if test="position() &gt; 1"><xsl:text> — </xsl:text></xsl:if>
        <span class="witness">
          <xsl:if test="@xml:id"><xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute></xsl:if>
          <xsl:apply-templates/>
          <!-- 24/11 : page citée du Cartulaire blanc (@facs = image IIIF de l'IRHT, @corresp = manifeste) : vignette dots-vue. -->
          <xsl:if test="starts-with(@facs, 'https://')">
            <a class="pb" href="{@facs}" data-manifest="{@corresp}" title="Voir le cartulaire"/>
          </xsl:if>
        </span>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$type = 'ind' or ($type = 'autre' and tei:head)">
        <div class="indiqué-ig tei-docs-{$type}">
          <xsl:if test="@xml:id"><xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute></xsl:if>
          <p class="listWit-head"><b><xsl:value-of select="$label"/><xsl:text>&#160;:</xsl:text></b></p>
          <p class="tei-witnesses"><xsl:copy-of select="$witnesses"/></p>
        </div>
      </xsl:when>
      <xsl:otherwise>
        <p class="tei-docs-{$type}">
          <xsl:if test="@xml:id"><xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute></xsl:if>
          <xsl:if test="$label != ''">
            <span class="listWit-head"><b><xsl:value-of select="$label"/><xsl:text>&#160;: </xsl:text></b></span>
          </xsl:if>
          <xsl:copy-of select="$witnesses"/>
        </p>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Enveloppe dts:wrapper des fragments DTS : traversée sans rien produire (la copie locale de hteiml ne le fait pas encore). -->
  <xsl:template match="*[local-name() = 'wrapper']">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Rôle : Appel de note : <ref type="note"> qui renvoie à une note rangée dans div type="notes" ; lien vers la note, numéro @n. hteiml ne relie pas cet encodage (lien cassé #ref1). -->
  <xsl:template match="tei:ref[@type='note']">
    <xsl:variable name="noteid" select="substring-after(@target, '#')"/>
    <xsl:variable name="rang" select="count(preceding::tei:ref[@type='note'][@target = current()/@target])"/>
    <a class="noteref" href="#{$noteid}">
      <xsl:attribute name="id">
        <xsl:value-of select="$noteid"/>
        <xsl:text>_</xsl:text>
        <xsl:if test="$rang &gt; 0"><xsl:value-of select="$rang + 1"/></xsl:if>
      </xsl:attribute>
      <sup>
        <xsl:choose>
          <xsl:when test="@n"><xsl:value-of select="@n"/></xsl:when>
          <xsl:otherwise><xsl:call-template name="note-n"/></xsl:otherwise>
        </xsl:choose>
      </sup>
    </a>
  </xsl:template>

  <!-- Rôle : Note sans identifiant dans le texte : glose entre crochets, à sa place. -->
  <xsl:template match="tei:note[not(@xml:id) and not(parent::tei:div[@type = 'notes'])]" priority="8">
    <span class="gloss"> [<xsl:apply-templates/>]</span>
  </xsl:template>

  <!-- Rôle : Note sans identifiant dans une citation : pas reprise au pied de page (déjà dans la ligne). -->
  <xsl:template match="tei:note[not(@xml:id)][parent::tei:quote]" mode="fn" priority="9"/>

  <!-- Rôle : Appel de note dont la note n'existe pas : numéro seul, sans lien. -->
  <xsl:template match="tei:ref[@type='note'][not(key('sd-note-by-id', substring-after(@target, '#')))]" priority="9">
    <sup class="noteref-orphan">
      <xsl:choose>
        <xsl:when test="@n"><xsl:value-of select="@n"/></xsl:when>
        <xsl:otherwise><xsl:call-template name="note-n"/></xsl:otherwise>
      </xsl:choose>
    </sup>
  </xsl:template>

  <!-- Rôle : Bloc des notes (div type="notes") : pas rendu à sa place, les notes vont au pied de page. -->
  <xsl:template match="tei:div[@type = 'notes' or @type = 'footnotes']" priority="30"/>

  <!-- Rôle : Une note du bloc des notes, au pied de page : aside.note avec son numéro, lien de retour vers l'appel. -->
  <xsl:template match="tei:div[@type = 'notes' or @type = 'footnotes']//tei:note[@xml:id]" mode="fn" priority="20">
    <xsl:param name="resp"/>
    <xsl:if test="($resp = '' and not(@resp))
                  or (@resp and @resp = $resp)
                  or ($resp = '' and @resp and @resp != 'author' and @resp != 'editor')">
      <aside class="note" id="{@xml:id}">
        <xsl:choose>
          <xsl:when test="key('sd-ref-by-target', @xml:id)">
            <a class="noteback" href="#{@xml:id}_">
          <xsl:choose>
            <xsl:when test="key('sd-ref-by-target', @xml:id)[1]/@n">
              <xsl:value-of select="key('sd-ref-by-target', @xml:id)[1]/@n"/>
            </xsl:when>
            <xsl:when test="contains(@xml:id, '-n-')">
              <xsl:value-of select="substring-after(@xml:id, '-n-')"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:number count="tei:div[@type = 'notes' or @type = 'footnotes']//tei:note[@xml:id]" level="any" from="/"/>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:text>. </xsl:text>
        </a>
          </xsl:when>
          <xsl:otherwise>
            <span class="noteback-orphan">
          <xsl:choose>
            <xsl:when test="key('sd-ref-by-target', @xml:id)[1]/@n">
              <xsl:value-of select="key('sd-ref-by-target', @xml:id)[1]/@n"/>
            </xsl:when>
            <xsl:when test="contains(@xml:id, '-n-')">
              <xsl:value-of select="substring-after(@xml:id, '-n-')"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:number count="tei:div[@type = 'notes' or @type = 'footnotes']//tei:note[@xml:id]" level="any" from="/"/>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:text>. </xsl:text>
        </span>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:apply-templates/>
      </aside>
    </xsl:if>
  </xsl:template>

  <!-- ==== 3. PROPRE AU PROJET ==== -->
  <!-- 2026-10-30 : infobulle d'un sigle de témoin : hteiml y mettait tout le texte du <witness>, notes comprises
       (« …de Hyaudeport Sic B pour Byaudeport. ») ; ici la seule description du témoin (même modèle que cartulaires.xsl). -->
  <!-- Rôle : Infobulle du sigle d'un témoin : la seule description du témoin, sans ses notes. -->
  <xsl:template match="tei:witness" mode="a" priority="5">
    <a class="wit">
      <xsl:attribute name="href"><xsl:call-template name="href"/></xsl:attribute>
      <xsl:attribute name="title"><xsl:value-of select="normalize-space(string-join(.//text()[not(ancestor::tei:note or ancestor::tei:del or ancestor::*[self::tei:sic or self::tei:orig][parent::tei:choice[tei:corr or tei:reg]])], ''))"/></xsl:attribute>
      <xsl:choose>
        <xsl:when test="tei:label"><xsl:apply-templates select="tei:label/node()"/></xsl:when>
        <xsl:when test="@n"><xsl:value-of select="@n"/></xsl:when>
        <xsl:when test="@xml:id"><xsl:value-of select="@xml:id"/></xsl:when>
      </xsl:choose>
    </a>
  </xsl:template>
  <!-- Rôle : Monogramme sans texte : « (monogramme) ». -->
  <xsl:template match="tei:g[@rend = 'monogramme'][not(node())]" priority="5">
    <span class="monogramme">(monogramme)</span>
  </xsl:template>

  <!-- 2026-10-28 (Maxime : « Titres cités de façon abrégée … ce sont des références biblio, on peut mettre un truc
       générique ») : liste « sigle = référence » (hi rend="cite") rendue au format de la bibliographie commune
       (bibliographie.xsl, bloc CSS « bibliographie ») : une ligne par titre, sigle en petites capitales, retrait
       suspendu, année de parution à droite. -->
  <!-- Rôle : Liste « sigle = référence » (titres cités en abrégé) : rendue comme la bibliographie commune (sigle, retrait, année à droite). -->
  <xsl:template match="tei:list[tei:item[1]/*[1][self::tei:hi[@rend = 'cite']]]" priority="30" version="3.0">
    <div class="biblio">
      <ul class="listBibl biblio-liste">
        <xsl:for-each select="tei:item">
          <xsl:variable name="annee" select="(analyze-string(string(.), '1[0-9]{3}(-1[0-9]{3})?')//*:match)[last()]/string()"/>
          <li class="bibl">
            <span class="bibl-texte">
              <xsl:for-each select="node()">
                <xsl:choose>
                  <xsl:when test="self::tei:hi[@rend = 'cite']"><span class="sigle"><xsl:apply-templates/></span></xsl:when>
                  <xsl:otherwise><xsl:apply-templates select="."/></xsl:otherwise>
                </xsl:choose>
              </xsl:for-each>
            </span>
            <xsl:if test="$annee"><span class="bibl-annee"><xsl:value-of select="$annee"/></span></xsl:if>
          </li>
        </xsl:for-each>
      </ul>
    </div>
  </xsl:template>

  <!-- 2026-10-28 (Maxime : « la table des actes, ça se défend d'en faire un tableau analytique, donc fais-le ») :
       « Liste cumulative des actes édités » (512 actes, 7 colonnes) en tableau triable et filtrable (module commun
       tableau-filtrable.xsl, comportement dans elec.customJs.js). Date : année en data-sort (le tableau est déjà
       chronologique, l'ordre d'origine départage une même année), filtre de… à… ; Numéro : chapitre en data-f
       (filtre par chapitre), tri chapitre puis numéro ; Langue : liste ; Auteur : texte avec suggestions. Les lignes
       incomplètes (24, 5 ou 6 cellules) sont complétées de cellules vides. -->
  <!-- Rôle : Table des actes du Cartulaire blanc : tableau triable et filtrable (module tableau-filtrable.xsl). -->
  <xsl:template match="tei:div[@xml:id = 'sd-les-textes--cartulaire-blanc--parcourir--table-des-actes']//tei:table" priority="30" version="3.0"
      xmlns:tf="urn:elec:tableau-filtrable" xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="tf xs">
    <xsl:variable name="lignes" select="tei:row[position() gt 1]"/>
    <xsl:variable name="chapitre" select="function($c) { replace(normalize-space(string($c)), '\s*\d.*$', '') }"/>
    <xsl:variable name="annees" select="for $r in $lignes return xs:integer((analyze-string(string($r/tei:cell[1]), '\d{3,4}')//*:match)[1])"/>
    <xsl:variable name="chapitres" select="sort(distinct-values(for $r in $lignes return $chapitre($r/tei:cell[2])[. != '']))"/>
    <xsl:variable name="langues" select="distinct-values(for $r in $lignes return normalize-space($r/tei:cell[3])[. != ''])"/>
    <xsl:variable name="auteurs" select="sort(distinct-values(for $r in $lignes return normalize-space($r/tei:cell[5])[. != '']))"/>
    <xsl:variable name="entetes" select="for $c in tei:row[1]/tei:cell return normalize-space($c)"/>
    <div class="tf-cadre">
      <xsl:call-template name="tf-barre">
        <xsl:with-param name="total" select="count($lignes)"/>
        <xsl:with-param name="unite" select="'actes'"/>
      </xsl:call-template>
      <table class="tf-tableau" data-csv-nom="cartulaire-blanc-actes" data-csv-entetes="{string-join($entetes, '|')}">
        <thead>
          <tr>
            <xsl:for-each select="$entetes">
              <xsl:call-template name="tf-th">
                <xsl:with-param name="libelle" select="."/>
                <xsl:with-param name="numerique" select="position() = 1"/>
              </xsl:call-template>
            </xsl:for-each>
          </tr>
          <tr class="tf-filtres">
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="0"/><xsl:with-param name="libelle" select="'Date'"/><xsl:with-param name="type" select="'intervalle'"/><xsl:with-param name="min" select="min($annees)"/><xsl:with-param name="max" select="max($annees)"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="1"/><xsl:with-param name="libelle" select="'Chapitre'"/><xsl:with-param name="type" select="'liste'"/><xsl:with-param name="options" select="$chapitres"/><xsl:with-param name="tous" select="'Tous les chapitres'"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="2"/><xsl:with-param name="libelle" select="'Langue'"/><xsl:with-param name="type" select="'liste'"/><xsl:with-param name="options" select="$langues"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="3"/><xsl:with-param name="libelle" select="'Regeste'"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="4"/><xsl:with-param name="libelle" select="'Auteur de l’acte'"/><xsl:with-param name="suggestions" select="$auteurs"/><xsl:with-param name="liste" select="'cb-auteurs'"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="5"/><xsl:with-param name="libelle" select="'Pages'"/></xsl:call-template>
            <xsl:call-template name="tf-filtre"><xsl:with-param name="col" select="6"/><xsl:with-param name="libelle" select="'Notice'"/></xsl:call-template>
          </tr>
        </thead>
        <tbody>
          <xsl:for-each select="$lignes">
            <xsl:variable name="r" select="."/>
            <xsl:variable name="i" select="position()"/>
            <tr data-o="{$i}">
              <xsl:for-each select="1 to 7">
                <xsl:variable name="k" select="."/>
                <xsl:variable name="c" select="$r/tei:cell[$k]"/>
                <xsl:variable name="t" select="normalize-space(string($c))"/>
                <td>
                  <xsl:choose>
                    <xsl:when test="$k = 1"><xsl:attribute name="data-sort" select="($annees[$i], '')[1]"/><xsl:attribute name="data-f" select="tf:plat($t)"/></xsl:when>
                    <xsl:when test="$k = 2"><xsl:attribute name="data-sort" select="concat($chapitre($c), ' ', format-number(xs:integer((replace($t, '^\D*(\d+).*$', '$1')[matches(., '^\d+$')], 0)[1]), '0000'))"/><xsl:attribute name="data-f" select="tf:plat($chapitre($c))"/></xsl:when>
                    <xsl:otherwise><xsl:attribute name="data-sort" select="$t"/><xsl:attribute name="data-f" select="tf:plat($t)"/></xsl:otherwise>
                  </xsl:choose>
                  <xsl:choose>
                    <xsl:when test="$t = '' and empty($c/*)"><span class="tf-vide">–</span></xsl:when>
                    <xsl:otherwise><xsl:apply-templates select="$c/node()"/></xsl:otherwise>
                  </xsl:choose>
                </td>
              </xsl:for-each>
            </tr>
          </xsl:for-each>
        </tbody>
      </table>
    </div>
  </xsl:template>

  <!-- Rôle : Tableaux « Nb. actes » / « Édition de la notice » : première ligne en en-têtes de colonne (th). -->
  <xsl:template match="tei:table[tei:row[1]/tei:cell[last()][normalize-space(.) = ('Nb. actes', 'Édition de la notice dans l’inventaire')]]/tei:row[1]/tei:cell" priority="5">
    <th scope="col">
      <xsl:if test="@cols &gt; 1"><xsl:attribute name="colspan" select="@cols"/></xsl:if>
      <xsl:if test="@rows &gt; 1"><xsl:attribute name="rowspan" select="@rows"/></xsl:if>
      <xsl:apply-templates/>
    </th>
  </xsl:template>

  <!-- Rôle : tei:summary (non géré par hteiml) : div.summary. -->
  <xsl:template match="tei:summary" priority="20">
    <div class="summary"><xsl:apply-templates/></div>
  </xsl:template>

  <!-- Rôle : tei:msName (non géré par hteiml) : span.msName. -->
  <xsl:template match="tei:msName" priority="20">
    <span class="msName"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- Rôle : tei:am, signe d'abréviation (non géré par hteiml) : span.am. -->
  <xsl:template match="tei:am" priority="20">
    <span class="am"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- Rôle : Auteur de l'acte (front/docAuthor) : non affiché, il figure dans l'index des auteurs. -->
  <xsl:template match="tei:front/tei:docAuthor" priority="12"/>

  <!-- Rôle : Date de l'acte : p.tei-docDate (la ligne « URL de cette page » de l'ancien site est retirée). -->
  <xsl:template match="tei:front/tei:docDate" priority="12">
    <p class="tei-docDate"><xsl:apply-templates/></p>
    <!-- 2026-10-19 (cartulaires) : ligne « URL de cette page » du site Pleade retirée, comme dans les autres cartulaires. -->
  </xsl:template>

  <!-- Rôle : Lieu de la date : précédé de « . — ». -->
  <xsl:template match="tei:front/tei:docDate/tei:placeName" priority="12">
    <xsl:text>. — </xsl:text>
    <xsl:apply-imports/>
  </xsl:template>

  <!-- Rôle : Identifiant HTML d'un app ou d'une div sans xml:id : préfixé par l'id de l'acte (ancres stables d'un fragment à l'autre) ; sinon, celui de hteiml. -->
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

  <!-- 2026-10-19 (cartulaires) : numéro d'acte en chiffres romains, sans le nom du chapitre, comme dans les
       autres cartulaires (« Dugny 13 » → « XIII », « Beaurain 58a » → « LVIIIa », « Rueil 1. Acte faux » →
       « I. Acte faux »). Un titre d'une autre forme est rendu tel quel. -->
  <!-- Rôle : Titre de l'acte : n° en chiffres romains, sans le nom du chapitre (« Dugny 13 » → « XIII »). -->
  <xsl:template match="tei:front/tei:titlePart" priority="12">
    <xsl:variable name="t" select="normalize-space(.)"/>
    <h1 class="tei-doc-title">
      <xsl:choose>
        <xsl:when test="matches($t, '^\S.*?\s(\d+)([a-z]?)(.*)$') and ancestor::tei:text[contains(@xml:id, '-acte')]">
          <xsl:analyze-string select="$t" regex="^\S.*?\s(\d+)([a-z]?)(.*)$">
            <xsl:matching-substring>
              <xsl:number value="xs:integer(regex-group(1))" format="I" xmlns:xs="http://www.w3.org/2001/XMLSchema"/>
              <xsl:value-of select="concat(regex-group(2), regex-group(3))"/>
            </xsl:matching-substring>
          </xsl:analyze-string>
        </xsl:when>
        <xsl:otherwise><xsl:apply-templates/></xsl:otherwise>
      </xsl:choose>
    </h1>
  </xsl:template>

  <!-- Rôle : Date dans la ligne de date : span.tei-date. -->
  <xsl:template match="tei:front/tei:docDate/tei:date" priority="12">
    <span class="tei-date"><xsl:apply-templates/></span>
  </xsl:template>

  <!-- Rôle : Analyse de l'acte : div.tei-summary. -->
  <xsl:template match="tei:front/tei:div[@type = 'summary']" priority="12">
    <div class="tei-summary"><xsl:apply-templates/></div>
  </xsl:template>

  <!-- Rôle : Corps de l'acte : div.tei-doc-body. -->
  <xsl:template match="tei:text/tei:body" priority="12">
    <div class="tei-doc-body"><xsl:apply-templates/></div>
  </xsl:template>

  <!-- Rôle : Commentaire et transcription (et tradition hors en-tête) : précédés d'un filet <hr/>. -->
  <xsl:template match="tei:body/tei:div[@type = ('tradition', 'comments', 'transcription')]" priority="12">
    <hr/>
    <div class="tei-{@type}">
      <xsl:if test="@xml:lang"><xsl:attribute name="lang" select="@xml:lang"/></xsl:if>
      <xsl:apply-templates/>
    </div>
  </xsl:template>

  <!-- Rôle : Groupe de textes à la racine du document : non rendu (les actes sont servis un par un). -->
  <xsl:template match="tei:TEI[tei:teiHeader]/tei:text/tei:group" priority="15"/>

  <!-- Rôle : tei:text : modèle de hteiml repris, avec les notes au pied de chaque acte et sans regroupement par page. -->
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

  <!-- Rôle : Sous-partie d'une page de présentation : section.sd-subpart avec un titre h3. -->
  <xsl:template match="tei:div[@type='subpart']" priority="12">
    <section class="sd-subpart">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <h3 class="sd-subpart-title"><xsl:value-of select="tei:head[1]"/></h3>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </section>
  </xsl:template>

  <!-- Rôle : Page de présentation (div type="page") : article.sd-static-page.
       Le titre suit la profondeur éditoriale : seul le titre de la page courante est un h1. -->
  <xsl:template match="tei:div[@type='page']" priority="12">
    <article class="sd-static-page">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <xsl:if test="@corresp">
        <xsl:attribute name="data-legacy-source"><xsl:value-of select="@corresp"/></xsl:attribute>
      </xsl:if>
      <xsl:element name="{concat('h', min((count(ancestor::tei:div[@type = 'page']) + 1, 6)))}">
        <xsl:attribute name="class">sd-page-title</xsl:attribute>
        <xsl:value-of select="tei:head[1]"/>
      </xsl:element>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </article>
  </xsl:template>

  <!-- Rôle : Paragraphe-titre de niveau 2 de l'ancien site : h2.sd-legacy-h2. -->
  <xsl:template match="tei:p[starts-with(@rend,'heading-h2')]" priority="12">
    <h2 class="sd-legacy-h2"><xsl:apply-templates/></h2>
  </xsl:template>

  <!-- Rôle : Paragraphe-titre de niveau 3 de l'ancien site : h3.sd-legacy-h3. -->
  <xsl:template match="tei:p[starts-with(@rend,'heading-h3')]" priority="12">
    <h3 class="sd-legacy-h3"><xsl:apply-templates/></h3>
  </xsl:template>

  <!-- Rôle : « Retour au début » : paragraphe normal, ou sans alinéa selon ce qui précède. -->
  <xsl:template match="tei:trailer[@type = 'retour-debut']" priority="12">
    <xsl:variable name="prev" select="preceding-sibling::*[not(self::tei:pb)][1]"/>
    <p>
      <xsl:attribute name="class">
        <xsl:choose>
          <xsl:when test="contains('-–—', substring(normalize-space($prev), 1, 1))">p</xsl:when>
          <xsl:when test="local-name($prev) = 'p' and translate($prev, '*∾  ', '') != ''">p</xsl:when>
          <xsl:otherwise>p noindent</xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:apply-templates/>
    </p>
  </xsl:template>

  <!-- Rôle : Bloc de recherche : texte et lien vers la recherche plein texte de l'application. -->
  <xsl:template match="tei:div[@type='search']" priority="30">
    <section class="sd-search" id="sd-search">
      <h2>Rechercher dans les chartes éditées</h2>
      <p class="sd-search-help">La recherche plein texte dans les actes du Cartulaire blanc
        (Beaurain, Dugny, Pierrefitte, Rueil, Saint-Martin, Tremblay, Ully) se fait avec le
        moteur de recherche de l’application, alimenté par l’index dots-cli-es.</p>
      <p class="sd-search-go"><a class="sd-search-link" href="../search">Ouvrir la recherche plein texte</a></p>
    </section>
  </xsl:template>

  <!-- Rôle : Image de l'ancien site (legacy-source/assets) : img.sd-graphic vers la copie locale. -->
  <xsl:template match="tei:graphic[starts-with(@url, 'legacy-source/assets/')]" priority="12">
    <img class="sd-graphic" loading="lazy" src="{$sd-images}assets/{substring-after(@url, 'legacy-source/assets/')}" alt="{normalize-space(@n)}"/>
  </xsl:template>

  <!-- Rôle : Saut de page dont l'image est IIIF (Cartulaire blanc numérisé par l'IRHT, 24/11) : lien a.pb vers
       l'image, avec son manifeste (@corresp) ; dots-vue en fait une vignette en marge qui ouvre Mirador sur la vue.
       Libellé « Cartulaire blanc, tome 1 (LL 1157), page N ». Pages « Images du Cartulaire blanc » : seule la
       première image d'un chapitre ou d'un tome porte la vignette (« Feuilleter… ») ; le reste se parcourt dans Mirador. -->
  <xsl:template match="tei:pb[starts-with(@facs, 'https://')]" priority="21">
    <xsl:variable name="tome" select="if (contains(@corresp, 'fe28wcx1rnz1') or contains(@corresp, 'saint-denis-LL1158')) then '2' else '1'"/>
    <xsl:variable name="galerie" select="exists(ancestor-or-self::tei:div[starts-with(@xml:id, 'sd-les-images--images-cb--')])"/>
    <xsl:variable name="premiere" select="generate-id(.) = generate-id((ancestor::tei:div[@type = ('subpart', 'page')][1]//tei:pb[@facs])[1])"/>
    <xsl:variable name="libelle">
      <xsl:choose>
        <xsl:when test="$galerie and ancestor::tei:div[@type = 'subpart']">
          <xsl:value-of select="concat('Feuilleter les images du chapitre « ', normalize-space(ancestor::tei:div[@type = 'subpart'][1]/tei:head[1]), ' »')"/>
        </xsl:when>
        <xsl:when test="$galerie">
          <xsl:value-of select="concat('Feuilleter les images de ', normalize-space(ancestor-or-self::tei:div[@type = 'page'][starts-with(@xml:id, 'sd-les-images--images-cb--')][1]/tei:head[1]))"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat('Cartulaire blanc, tome ', $tome, ' (LL 115', 6 + number($tome), ')', if (normalize-space(@n) != '') then concat(', page ', normalize-space(@n)) else '')"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$galerie and not($premiere)"/>
      <xsl:otherwise>
        <span class="sd-pb sd-pb-iiif">
          <a class="pb" href="{@facs}" data-manifest="{@corresp}"/>
          <!-- 2026-12-08 (Maxime, Beaurain 87) : dans le texte des actes, la vignette seule, sans le libellé
               « Cartulaire blanc, tome 1 (LL 1157), page N » ; il reste sur les pages « Images du Cartulaire blanc ». -->
          <xsl:if test="$galerie">
            <span class="sd-folio-libelle"><xsl:value-of select="$libelle"/></span>
          </xsl:if>
        </span>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Saut de page avec fac-similé : folio dépliable (« Cartulaire blanc, tome 1 (LL 1157), page N » puis l'image). -->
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
    <!-- 2026-11-12 : pages « Images du Cartulaire blanc » (une par tome) : la page quand un chapitre la cite,
         sinon le numéro de la vue dans le nom du fichier des Archives nationales (0231R). -->
    <xsl:variable name="galerie" select="exists(ancestor-or-self::tei:div[starts-with(@xml:id, 'sd-les-images--images-cb--')])"/>
    <xsl:variable name="vue" select="replace($fichier, '^.*_(\d+[RV])_L\.jpg$', '$1')"/>
    <xsl:variable name="libelle">
      <xsl:if test="$galerie">
        <xsl:choose>
          <xsl:when test="ancestor::tei:div[@type = 'subpart']">
            <xsl:value-of select="concat('Feuilleter les images du chapitre « ', normalize-space(ancestor::tei:div[@type = 'subpart'][1]/tei:head[1]), ' »')"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="concat('Feuilleter les images de ', normalize-space(ancestor-or-self::tei:div[@type = 'page'][starts-with(@xml:id, 'sd-les-images--images-cb--')][1]/tei:head[1]))"/>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:if>
      <xsl:if test="not($galerie)">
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
      </xsl:if>
    </xsl:variable>
    <!-- Les pages « Images du Cartulaire blanc » donnent un lien de consultation simple :
         le tome commence au début ; un chapitre à sa première image. -->
    <xsl:variable name="premiere" select="generate-id(.) = generate-id((ancestor::tei:div[@type = ('subpart', 'page')][1]//tei:pb[@facs])[1])"/>
    <xsl:choose>
      <xsl:when test="$galerie and $premiere">
        <p class="sd-gallery-link">
          <a href="http://saint-denis.enc.sorbonne.fr/images/{$serie}/voir.html{if (ancestor::tei:div[@type = 'subpart']) then concat('?ns=', $fichier) else ''}" target="_blank" rel="noopener">
            <xsl:value-of select="$libelle"/>
          </a>
        </p>
      </xsl:when>
      <xsl:when test="$galerie"/>
      <xsl:otherwise>
    <details class="sd-folio sd-pb">
      <summary>
        <span class="sd-folio-libelle">
          <xsl:value-of select="if (normalize-space($libelle) != '') then $libelle else $fichier"/>
        </span>
      </summary>
      <img class="sd-folio-img" loading="lazy" src="{$sd-images}{$serie}/{$fichier}"
           alt="{if (normalize-space($libelle) != '') then $libelle else $fichier}"/>
    </details>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Développement d'abréviation : sans les crochets que met hteiml. -->
  <xsl:template match="tei:expan" priority="20">
    <xsl:apply-templates/>
  </xsl:template>

  <!-- Rôle : Lettres restituées : entre parenthèses (span.sd-ex). -->
  <xsl:template match="tei:ex" priority="20">
    <span class="sd-ex">
      <xsl:text>(</xsl:text>
      <xsl:apply-templates/>
      <xsl:text>)</xsl:text>
    </span>
  </xsl:template>

  <!-- Rôle : Liste des annexes sans titre : précédée de « Documents annexes ». -->
  <xsl:template match="tei:div[@type = 'appendices']/tei:list[not(tei:head)]" priority="12">
    <p class="sd-annexes-label">Documents annexes</p>
    <xsl:apply-imports/>
  </xsl:template>

  <!-- Rôle : Résumé court : non affiché. -->
  <xsl:template match="tei:div[@type = 'short-summary']" priority="12"/>

  <!-- Rôle : Index des auteurs d'actes : initiales, vedettes, « N occurrences » dépliable, renvois. -->
  <xsl:template match="tei:div[@type = 'index'][starts-with(@xml:id, 'sd-index-auteurs-')]"
                priority="16">
    <xsl:variable name="cle" select="substring-after(@xml:id, 'sd-index-auteurs-')"/>
    <section class="sd-index-auteurs" id="{@xml:id}">
      <h2 class="sd-index-auteurs-titre">
        <xsl:value-of select="tei:head[1]"/>
      </h2>
      <!-- 2026-11-13 (Maxime) : ni phrase « N termes, N renvois. Index reconstitué… » (note de fabrication, absente du site
           d’origine) ni barre des initiales (index trop court) ; les initiales restent en intertitres. -->
      <xsl:for-each select="tei:list">
        <div class="sd-index-groupe" id="sd-index-auteurs-{$cle}-{translate(@n, '*', '0')}">
          <h3 class="sd-index-initiale"><xsl:value-of select="tei:head[1]"/></h3>
          <ul class="sd-index-termes">
            <xsl:for-each select="tei:item">
              <!-- 2026-11-05 : présentation des index MH (vedette, puis « N occurrences » dépliable). -->
              <li class="sd-index-terme">
                <span class="sd-index-libelle"><xsl:value-of select="tei:term"/></span>
                <details class="sd-index-details">
                  <summary class="sd-index-sommaire">
                    <xsl:value-of select="@n"/>
                    <xsl:choose>
                      <xsl:when test="@n = '1'"> occurrence</xsl:when>
                      <xsl:otherwise> occurrences</xsl:otherwise>
                    </xsl:choose>
                  </summary>
                  <ul class="sd-index-renvois">
                    <xsl:for-each select="tei:ptr">
                      <li><xsl:call-template name="sd-index-renvoi"/></li>
                    </xsl:for-each>
                  </ul>
                </details>
              </li>
            </xsl:for-each>
          </ul>
        </div>
      </xsl:for-each>
    </section>
  </xsl:template>

  <!-- Rôle : Index des auteurs en mode li : rien (pas d'entrée de sommaire). -->
  <xsl:template match="tei:div[@type = 'index'][starts-with(@xml:id, 'sd-index-auteurs-')]"
                mode="li" priority="16"/>

  <!-- Rôle : Pages « Parcourir » (Cartulaire blanc, Inventaire) : article.sd-page-parcourir. -->
  <xsl:template match="tei:div[@type = 'page']
                              [@xml:id = 'sd-les-textes--cartulaire-blanc--parcourir'
                               or @xml:id = 'sd-les-textes--inventaire--parcourir']"
                priority="16">
    <article class="sd-static-page sd-page-parcourir" id="{@xml:id}">
      <xsl:if test="@corresp">
        <xsl:attribute name="data-legacy-source"><xsl:value-of select="@corresp"/></xsl:attribute>
      </xsl:if>
      <h1 class="sd-page-title"><xsl:value-of select="tei:head[1]"/></h1>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </article>
  </xsl:template>

  <!-- ==== 4. MÉCANISMES COMMUNS : tableau filtrable (tf-*), liens vers l'ancien site (D5), liens internes entre fragments ==== -->

  <!-- Rôle : sommaire des images du Cartulaire blanc. Chaque entrée mène vers son
       fragment éditorial (tome ou chapitre), et non directement vers la visionneuse. -->
  <xsl:template match="tei:div[@xml:id = 'sd-les-images--images-cb']//tei:ref[starts-with(@target, '#sd-les-images--images-cb--')]" priority="30">
    <a class="sd-internal" href="?refId={substring-after(@target, '#')}"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- Rôle : Renvoi à une illustration : image dépliable, lien vers le PDF, ou mention de son absence. -->
  <xsl:template match="tei:ref[starts-with(@target, 'illustrations/')] | tei:ptr[starts-with(@target, 'illustrations/')]" priority="12">
    <xsl:variable name="file" select="substring-after(@target, 'illustrations/')"/>
    <xsl:variable name="jointe" select="substring-after(@facs, 'images/saint-denis/illustrations/')"/>
    <xsl:choose>
      <xsl:when test="$jointe">
        <xsl:variable name="src" select="concat($sd-images, 'illustrations/', $jointe)"/>
        <xsl:choose>
          <xsl:when test="ends-with(lower-case($file), '.pdf') or ends-with(lower-case(string($jointe)), '.pdf')">
            <a class="sd-illustration-pdf" href="{$sd-fichiers}/images/saint-denis/illustrations/{$jointe}" target="_blank" rel="noopener">
              <xsl:apply-templates/>
              <xsl:text> (PDF)</xsl:text>
            </a>
          </xsl:when>
          <xsl:otherwise>
            <details class="sd-illustration">
              <summary><span class="sd-illustration-libelle"><xsl:apply-templates/></span></summary>
              <img class="sd-illustration-img" loading="lazy" src="{$src}" alt="{normalize-space(.)}"/>
            </details>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:when>
      <xsl:otherwise>
        <span class="sd-illustration-absente" title="Illustration du site d’origine absente de cette copie ({$file})">
          <xsl:apply-templates/>
        </span>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle (25/11, mis à jour 08/12) : renvoi vers une image Nakala du dépôt Saint-Denis (nkl.9b4el93a).
       Inventaire général (LL 1189-1191, ex-liens SIV) : lien vers l'image, nouvel onglet.
       Cartulaire blanc (LL 1157-1158) : dans la table des actes, renvoi direct vers l'acte édité (où la vignette
       ouvre Mirador) ; ailleurs, renvoi vers la page du tome dans « Images du Cartulaire blanc » (sans <details>). -->
  <xsl:template match="tei:ref[starts-with(@target, 'https://api.nakala.fr/iiif/')]" priority="18">
    <xsl:variable name="acte-ref" select="if (ancestor::tei:div[@xml:id = 'sd-les-textes--cartulaire-blanc--parcourir--table-des-actes'])
        then (ancestor::tei:row[1]/tei:cell[2]//tei:ref[starts-with(@target, 'http://saint-denis.enc.sorbonne.fr/cartulaire/tome1/')])[1]
        else ()"/>
    <xsl:choose>
      <xsl:when test="some $d in ('nkl.3071p6i6', 'nkl.e8ead29u', 'nkl.27fah120') satisfies contains(@target, $d)">
        <a class="lien-archives-nationales lien-nakala" href="{@target}" target="_blank" rel="noopener" title="Voir l'image"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="exists($acte-ref)">
        <xsl:variable name="rendu"><xsl:apply-templates select="$acte-ref"/></xsl:variable>
        <xsl:variable name="href" select="($rendu//*:a/@href)[1]"/>
        <xsl:choose>
          <xsl:when test="$href">
            <a class="sd-internal" href="{$href}" title="Consulter l'acte dans le Cartulaire blanc"><xsl:apply-templates/></a>
          </xsl:when>
          <xsl:otherwise>
            <xsl:variable name="tome" select="if (contains(@target, 'nkl.76dcd10a')) then '2' else '1'"/>
            <a class="sd-internal" href="{$sd-vers-sd}cartulaire-blanc-images?refId=sd-les-images--images-cb--tome{$tome}"
               title="Consulter le Cartulaire blanc, tome {$tome} (Archives nationales, LL {if ($tome = '1') then '1157' else '1158'})"><xsl:apply-templates/></a>
          </xsl:otherwise>
        </xsl:choose>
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

  <!-- Rôle : Renvoi à une page du cartulaire ou de l'inventaire (voir.html?ns=…) : folio dépliable avec l'image. -->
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

  <!-- Rôle : Renvoi à la visionneuse de l'ancien site sans page précise : texte avec infobulle (pas d'équivalent ici). -->
  <xsl:template match="tei:ref[contains(@target, 'images/cartulaireblanc/') or contains(@target, 'images/inventaire/')]
                              [contains(@target, '/voir.html')][not(contains(@target, 'ns='))]"
                priority="15">
    <xsl:variable name="serie" select="substring-before(substring-after(@target, 'images/'), '/voir.html')"/>
    <xsl:variable name="n" select="normalize-space(@n)"/>
    <span class="sd-visionneuse-absente">
      <xsl:attribute name="title">
        <xsl:choose>
          <xsl:when test="$n &gt; 0">
            <xsl:text>La visionneuse de l'ancien site n'a pas d'équivalent ici. Sur cette série, </xsl:text>
            <xsl:value-of select="$n"/>
            <xsl:text> pages sont conservées en local : elles se déplient depuis les renvois du corpus qui les désignent.</xsl:text>
          </xsl:when>
          <xsl:otherwise>
            <xsl:text>La visionneuse de l'ancien site n'a pas d'équivalent ici : aucune image de cette série n'a été rapatriée.</xsl:text>
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:apply-templates/>
      <xsl:if test="not(node())"><xsl:value-of select="$serie"/></xsl:if>
    </span>
  </xsl:template>

  <!-- Rôle : « acte(s) Beaurain 12 » dans le texte : le numéro devient un lien vers l'acte. -->
  <xsl:template priority="5"
      match="text()[not(ancestor::tei:ref)]
                   [ancestor::tei:p or ancestor::tei:note or ancestor::tei:item or ancestor::tei:witness]
                   [matches(., concat('actes?[\s&#160;]+(', $sd-chap-motif, ')[\s&#160;]*(n[\s&#160;]*[°o][\s&#160;]*)?\d'))]">
    <xsl:analyze-string select="."
        regex="{concat('(actes?[\s&#160;]+(', $sd-chap-motif, ')[\s&#160;]*(?:n[\s&#160;]*[°o][\s&#160;]*)?)(\d+[a-z]?)')}">
      <xsl:matching-substring>
        <xsl:value-of select="regex-group(1)"/>
        <xsl:call-template name="sd-lien-acte">
          <xsl:with-param name="chapitre" select="regex-group(2)"/>
          <xsl:with-param name="numero" select="regex-group(3)"/>
        </xsl:call-template>
      </xsl:matching-substring>
      <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

  <!-- Rôle : Même chose quand « n° » est écrit avec un o en exposant (<hi>o</hi>). -->
  <xsl:template priority="6"
      match="text()[not(ancestor::tei:ref)]
                   [preceding-sibling::node()[1][self::tei:hi][normalize-space() = 'o']]
                   [matches(., '^\s*\d')]
                   [matches(string(preceding-sibling::node()[2]),
                            concat('actes?\s+(', $sd-chap-motif, ')\s*n\s*$'))]">
    <xsl:variable name="avant" select="string(preceding-sibling::node()[2])"/>
    <xsl:variable name="chap">
      <xsl:for-each select="tokenize($sd-chap-motif, '\|')">
        <xsl:if test="matches($avant, concat('actes?\s+', ., '\s*n\s*$'))">
          <xsl:value-of select="."/>
        </xsl:if>
      </xsl:for-each>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="string($chap) != ''">
        <xsl:analyze-string select="." regex="^(\s*)(\d+[a-z]?)">
          <xsl:matching-substring>
            <xsl:value-of select="regex-group(1)"/>
            <xsl:call-template name="sd-lien-acte">
              <xsl:with-param name="chapitre" select="string($chap)"/>
              <xsl:with-param name="numero" select="regex-group(2)"/>
            </xsl:call-template>
          </xsl:matching-substring>
          <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
        </xsl:analyze-string>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Fabrique le lien vers un acte (appelé par les deux modèles précédents et par celui de l'Inventaire). -->
  <xsl:template name="sd-lien-acte">
    <xsl:param name="chapitre"/>
    <xsl:param name="numero"/>
    <xsl:variable name="rid" select="lower-case($chapitre)"/>
    <a class="sd-acte-renvoi" title="Aller à l'acte {$chapitre} n° {$numero}"
       href="{$sd-vers-chapitres}{$rid}?refId={$rid}-acte{$numero}">
      <xsl:value-of select="$numero"/>
    </a>
  </xsl:template>

  <!-- Rôle : Témoin « indiqué » : « Inv. gén. II, n° 1234 » devient un lien vers la notice de l'Inventaire (sauf lacunes), les renvois aux actes aussi. -->
  <xsl:template priority="7"
      match="text()[not(ancestor::tei:ref)]
                   [ancestor::tei:witness[contains(@xml:id, '-indiqué-ig')]]
                   [matches(., $sd-ig-motif)]">
    <xsl:analyze-string select="." regex="{$sd-ig-motif}">
      <xsl:matching-substring>
        <xsl:variable name="v" select="string-length(regex-group(1))"/>
        <xsl:variable name="num" select="regex-group(4)"/>
        <xsl:variable name="n" select="number($num)"/>
        <xsl:choose>
          <xsl:when test="(($v = 1 and $n &gt;= 1 and $n &lt;= 1181)
                           or ($v = 2 and $n &gt;= 1182 and $n &lt;= 3195)
                           or ($v = 3 and $n &gt;= 3196 and $n &lt;= 3253))
                          and not(contains($sd-ig-lacunes, concat(' ', $v, '-', $num, ' ')))">
            <a class="sd-inventaire sd-ig-renvoi"
               title="Notice n° {$num} de l'Inventaire général, tome {regex-group(1)}"
               href="{$sd-vers-isd}ISD-vol{$v}?refId=ISD-vol{$v}_notice{$num}">
              <xsl:value-of select="."/>
            </a>
          </xsl:when>
          <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
        </xsl:choose>
      </xsl:matching-substring>
      <xsl:non-matching-substring>
        <xsl:analyze-string select="."
            regex="{concat('(actes?[\s&#160;]+(', $sd-chap-motif, ')[\s&#160;]*(?:n[\s&#160;]*[°o][\s&#160;]*)?)(\d+[a-z]?)')}">
          <xsl:matching-substring>
            <xsl:value-of select="regex-group(1)"/>
            <xsl:call-template name="sd-lien-acte">
              <xsl:with-param name="chapitre" select="regex-group(2)"/>
              <xsl:with-param name="numero" select="regex-group(3)"/>
            </xsl:call-template>
          </xsl:matching-substring>
          <xsl:non-matching-substring><xsl:value-of select="."/></xsl:non-matching-substring>
        </xsl:analyze-string>
      </xsl:non-matching-substring>
    </xsl:analyze-string>
  </xsl:template>

  <!-- Rôle : Lien vers le Du Cange de l'ancien site : vers le Du Cange de l'ÉLEC. -->
  <xsl:template match="tei:ref[contains(@target, 'ducange.enc.sorbonne.fr/')]" priority="14">
    <xsl:variable name="cible" select="substring-after(@target, 'ducange.enc.sorbonne.fr/')"/>
    <xsl:variable name="brut" select="replace(replace(upper-case(substring-before(concat($cible, '#'), '#')), '%20', ''), ' ', '')"/>
    <xsl:variable name="entree" select="if ($brut = 'PERTICA') then 'PERTICA1' else if ($brut = 'NUMMATA') then 'NUMISMA' else $brut"/>
    <xsl:variable name="ancre" select="substring-after($cible, '#')"/>
    <a href="{$elec-base}/ducange/document/ducange_{substring($entree, 1, 1)}?refId={$entree}{if ($ancre != '') then concat('#', $ancre) else ''}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- Rôle : Téléchargement (.zip) de l'ancien site : copie locale. -->
  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')][ends-with(lower-case(@target), '.zip')]"
                priority="16">
    <a class="sd-telechargement"
       href="../../images/saint-denis/telechargements/{tokenize(@target, '/')[last()]}"
       target="_blank" rel="noopener">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- Rôle : Lien vers la recherche avancée de l'ancien site : recherche de l'application. -->
  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')][contains(@target, 'recherche-avancee.html')]"
                priority="16">
    <a class="sd-recherche-locale" href="../search" title="Recherche dans la collection Saint-Denis.">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- Rôle : Renvoi interne à un acte (#rueil-acte12) : lien vers l'acte dans son chapitre, avec correction des renvois faux de Rueil et d'Ully. -->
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

  <!-- Rôle : Renvoi vers un fichier (beaurain.xml#…) : lien vers le chapitre, l'acte ou la notice de l'Inventaire. -->
  <xsl:template match="tei:ref[not(@type = 'note')][contains(@target, '.xml')][not(contains(@target, ':'))]" priority="12">
    <xsl:variable name="file" select="substring-before(@target, '.xml')"/>
    <xsl:variable name="frag" select="substring-after(@target, '#')"/>
    <xsl:choose>
      <xsl:when test="contains($sd-chapitres, concat(' ', $file, ' ')) and $frag != ''">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$file}?refId={$frag}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="contains($sd-chapitres, concat(' ', $file, ' '))">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$file}"><xsl:apply-templates/></a>
      </xsl:when>
      <!-- 2026-11-25 : renvoi au catalogue de Sonzogni (sonzogni.xml#sonzogni_022) : lien vers l'acte -->
      <xsl:when test="$file = 'sonzogni' and $frag != ''">
        <a class="sd-internal" href="{$sd-vers-chapitres}sonzogni?refId={$frag}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="starts-with($file, 'ISD-vol') and starts-with($frag, 'notice')">
        <a class="sd-inventaire" href="{$sd-vers-isd}{$file}?refId={$file}_{$frag}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise><xsl:apply-imports/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Renvoi vers un acte sans # (rueil-acte12) : lien vers l'acte. -->
  <xsl:template match="tei:ref[not(@type = 'note')][contains(@target, '-acte')][not(contains(@target, '#') or contains(@target, '/') or contains(@target, '.') or contains(@target, ':'))]" priority="12">
    <xsl:variable name="chap" select="substring-before(@target, '-acte')"/>
    <xsl:choose>
      <xsl:when test="contains($sd-chapitres, concat(' ', $chap, ' '))">
        <a class="sd-internal" href="{$sd-vers-chapitres}{$chap}?refId={@target}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise><xsl:apply-imports/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Adresse de l'ancien site d'un chapitre ou d'un acte : lien local. -->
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

  <!-- Rôle : Adresse de l'ancien site (racine ou chapitre) dans un idno : lien local (remplace huit modèles identiques, un par adresse). -->
  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][starts-with(normalize-space(.), 'http://saint-denis.enc.sorbonne.fr/')]" priority="14">
    <xsl:variable name="url" select="normalize-space(.)"/>
    <xsl:variable name="chap" select="substring-before(substring-after($url, '/cartulaire/tome1/'), '/')"/>
    <xsl:choose>
      <xsl:when test="$url = 'http://saint-denis.enc.sorbonne.fr/'">
        <a class="idno d5-local" href="../../cartulaires/"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:when test="contains($sd-chapitres, concat(' ', $chap, ' ')) and $url = concat('http://saint-denis.enc.sorbonne.fr/cartulaire/tome1/', $chap, '/')">
        <a class="idno d5-local" href="{$sd-vers-chapitres}{$chap}"><xsl:apply-templates/></a>
      </xsl:when>
      <xsl:otherwise><xsl:apply-imports/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rôle : Lien vers l'ancien site ÉLEC des cartulaires : page locale. -->
  <xsl:template match="tei:ref[@target = 'http://elec.enc.sorbonne.fr/cartulaires/']" priority="14">
    <a class="ref d5-local" href="{$elec-base}/cartulaires"><xsl:apply-templates/></a>
  </xsl:template>

  <!-- Rôle : Renvoi à une page de l'ancien site (#sd-…) absente du document : page du Cartulaire blanc ou du site de Saint-Denis qui la contient. -->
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

  <!-- Rôle : Adresse d'une notice de l'Inventaire sur l'ancien site : notice locale. -->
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

  <!-- Rôle : Fabrique le lien d'un renvoi de l'index des auteurs (acte ou notice de l'Inventaire). -->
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

  <!-- Rôle : Lien « index » de l'ancien site (navindex) : ancre vers l'index des auteurs, au bas de la page. -->
  <xsl:template match="tei:ref[contains(@target, 'enc.sorbonne.fr')]
                              [contains(@target, 'navindex.html')]"
                priority="18">
    <xsl:variable name="cle">
      <xsl:choose>
        <xsl:when test="contains(@target, 'base=ead')">inventaire</xsl:when>
        <xsl:otherwise>cartulaire</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <a class="sd-internal sd-index-ancre" href="{if ($cle = 'inventaire') then concat($sd-vers-chapitres, 'inventaire-index?refId=sd-index-auteurs-inventaire') else concat('#sd-index-auteurs-', $cle)}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>

  <!-- 2026-11-24 : modèles de la feuille du projet saint-denis nécessaires aux pages du site (parties, blocs en ligne,
       adresse de l'ancien site) et à la page des images de l'Inventaire, depuis que ces pages sont servies ici. -->
  <xsl:template match="tei:div[@type='part']" priority="12">
    <section class="sd-part">
      <xsl:if test="@xml:id">
        <xsl:attribute name="id"><xsl:value-of select="@xml:id"/></xsl:attribute>
      </xsl:if>
      <h1 class="head sd-part-title"><xsl:value-of select="tei:head[1]"/></h1>
      <xsl:apply-templates select="node()[not(self::tei:head[1])]"/>
    </section>
  </xsl:template>

  <xsl:template match="tei:ab[@type = 'legacy-inline']" priority="12">
    <xsl:apply-templates/>
  </xsl:template>

  <xsl:template match="tei:idno[not(@type = 'URI' and ../tei:title)][normalize-space(.) = 'http://saint-denis.enc.sorbonne.fr/']" priority="14">
    <a class="idno d5-local" href="../../cartulaires/"><xsl:apply-templates/></a>
  </xsl:template>

  <xsl:template match="tei:ref[contains(@target, 'images/inventaire/tome')][contains(@target, '/voir.html')][not(contains(@target, 'ns='))]"
                priority="16">
    <a class="sd-internal sd-site-page"
       href="{$sd-vers-isd}ISD-vol{substring(substring-before(substring-after(@target, 'images/inventaire/tome'), '/voir.html'), 1, 1)}">
      <xsl:apply-templates/>
    </a>
  </xsl:template>
</xsl:transform>
