<?xml version="1.0" encoding="UTF-8"?>
<!-- Contraintes de l'Inventaire général de Saint-Denis qui portent sur plusieurs éléments ; la structure est dans inventaire-saint-denis.rng. -->
<sch:schema xmlns:sch="http://purl.oclc.org/dsdl/schematron"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  queryBinding="xslt" xml:lang="fr">
  <sch:ns prefix="tei" uri="http://www.tei-c.org/ns/1.0"/>

  <xsl:key name="id" match="*[@xml:id]" use="@xml:id"/>

  <sch:pattern id="identifiants">
    <sch:rule context="tei:div[@type='notice']">
      <sch:assert test="starts-with(@xml:id, concat(/tei:TEI/@xml:id, '_notice'))">L'identifiant d'une notice commence par « <sch:value-of select="/tei:TEI/@xml:id"/>_notice ».</sch:assert>
      <sch:assert test="count(tei:list[@type='gloss']/tei:label[. = 'Notice numéro']) = 1">Une notice a un et un seul champ « Notice numéro ».</sch:assert>
      <sch:assert test="count(tei:list[@type='gloss']/tei:label[. = 'URL de cette page']) = 1">Une notice a un et un seul champ « URL de cette page ».</sch:assert>
    </sch:rule>
    <sch:rule context="*[@xml:id][not(self::tei:TEI)]">
      <sch:assert test="starts-with(@xml:id, concat(/tei:TEI/@xml:id, '_'))">Un identifiant commence par l'identifiant du tome (« <sch:value-of select="/tei:TEI/@xml:id"/>_ »).</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="adresse-de-la-notice">
    <sch:rule context="tei:list[@type='gloss']/tei:item[preceding-sibling::tei:label[1] = 'URL de cette page']">
      <sch:let name="attendu" value="concat('https://elec.chartes.psl.eu/cartulaires/document/', /tei:TEI/@xml:id, '?refId=', ../../@xml:id)"/>
      <sch:assert test="tei:ref/@target = $attendu">« URL de cette page » pointe vers <sch:value-of select="$attendu"/>.</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="dates">
    <sch:rule context="tei:date[@notBefore and @notAfter]">
      <sch:assert test="number(substring(@notBefore, 1, 4)) &lt;= number(substring(@notAfter, 1, 4))
        and (string-length(@notBefore) != string-length(@notAfter)
             or number(translate(@notBefore, '-', '')) &lt;= number(translate(@notAfter, '-', '')))">@notBefore (<sch:value-of select="@notBefore"/>) est postérieur à @notAfter (<sch:value-of select="@notAfter"/>).</sch:assert>
    </sch:rule>
  </sch:pattern>

  <sch:pattern id="renvois">
    <sch:rule context="tei:ref[starts-with(@target, '#')]">
      <sch:assert test="key('id', substring(@target, 2))">Renvoi sans cible dans le tome : <sch:value-of select="@target"/>.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:ref[starts-with(@target, 'ISD-vol') and contains(@target, '#')]">
      <sch:let name="cible" value="substring-after(@target, '#')"/>
      <sch:assert test="document(substring-before(@target, '#'), /)//*[@xml:id = $cible]">Renvoi sans cible dans l'Inventaire : <sch:value-of select="@target"/>.</sch:assert>
    </sch:rule>
    <sch:rule context="tei:ref[starts-with(@target, 'http://saint-denis.enc.sorbonne.fr')]">
      <sch:report test="true()" role="warning">Lien vers l'ancien site, fermé : <sch:value-of select="@target"/>.</sch:report>
    </sch:rule>
  </sch:pattern>
</sch:schema>
