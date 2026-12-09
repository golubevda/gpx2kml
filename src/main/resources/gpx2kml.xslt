<?xml version="1.0"?>
<xsl:stylesheet version="3.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:gec="https://github.com/golubevda/gpx2kml">
    <xsl:output method="xml" encoding="UTF-8"/>
    
    <xsl:param name="inputFiles"/>

    <xsl:param name="docName"/>
    <xsl:param name="geoLinkType"/>

    <xsl:variable name="inputDocuments" select="$inputFiles ! document(.)"/>

    <xsl:key name="cachesByCode"
             match="*[local-name()='wpt'][starts-with(*[local-name()='type'], 'Geocache|')]"
             use="normalize-space(*[local-name()='name'])"/>
    <xsl:key name="waypointsByCacheCode"
             match="*[local-name()='wpt'][starts-with(*[local-name()='type'], 'Waypoint|')]"
             use="normalize-space(substring-before(normalize-space(*[local-name()='name']), ':'))"/>

    <xsl:template name="main">
        <kml xmlns="http://www.opengis.net/kml/2.2">
            <Document id="caches">
                <name>
                    <xsl:choose>
                        <xsl:when test="$docName">
                            <xsl:value-of select="$docName"/>
                        </xsl:when>
                        <xsl:otherwise>Тайники</xsl:otherwise>
                    </xsl:choose>
                </name>
                <Folder>
                    <name>Caches</name>
                    <xsl:for-each select="$inputFiles">
                        <xsl:for-each
                                select="document(.)/*[local-name()='gpx']/*[local-name()='wpt'][starts-with(*[local-name()='type'], 'Geocache|')]">
                            <xsl:if test="gec:addToSet('caches', *[local-name()='name'])">
                                <xsl:call-template name="placeMarkCache"/>
                            </xsl:if>
                        </xsl:for-each>
                    </xsl:for-each>
                </Folder>
                <Folder>
                    <name>Waypoints</name>
                    <xsl:for-each select="$inputFiles">
                        <xsl:for-each
                                select="document(.)/*[local-name()='gpx']/*[local-name()='wpt'][starts-with(*[local-name()='type'], 'Waypoint|')]">
                            <xsl:if test="gec:addToSet('waypoints', *[local-name()='name'])">
                                <xsl:call-template name="placeMarkWaypoint"/>
                            </xsl:if>
                        </xsl:for-each>
                    </xsl:for-each>
                </Folder>
            </Document>
        </kml>
    </xsl:template>

    <xsl:template name="placeMarkCache">
        <Placemark xmlns="http://www.opengis.net/kml/2.2">
            <name>
                <xsl:value-of select="*[local-name()='desc']"/>
            </name>
            <description>
                <xsl:call-template name="description"/>
            </description>
            <Style>
                <IconStyle>
                    <color>
                        <xsl:call-template name="cacheTypeKmlColor">
                            <xsl:with-param name="code" select="*[local-name()='name']"/>
                        </xsl:call-template>
                    </color>
                </IconStyle>
            </Style>
            <Point>
                <coordinates>
                    <xsl:value-of select="@lon"/>,<xsl:value-of select="@lat"/>
                </coordinates>
            </Point>
        </Placemark>
    </xsl:template>

    <xsl:template name="placeMarkWaypoint">
        <xsl:variable name="waypointName" select="normalize-space(*[local-name()='name'])"/>
        <xsl:variable name="cacheCode" select="normalize-space(substring-before($waypointName, ':'))"/>
        <xsl:variable name="cache" select="($inputDocuments ! key('cachesByCode', $cacheCode, .))[1]"/>
        <xsl:variable name="cacheTitle" select="normalize-space($cache/*[local-name()='desc'])"/>
        <xsl:variable name="cacheName" select="if ($cacheTitle != '') then $cacheTitle else $cacheCode"/>
        <Placemark>
            <name>
                <xsl:value-of select="*[local-name()='name']"/>
            </name>
            <description>
                <xsl:choose>
                    <xsl:when test="$cache">
                        &lt;p&gt;<xsl:text>Точка тайника </xsl:text>
                        <xsl:call-template name="anchor">
                            <xsl:with-param name="href"
                                            select="gec:coordinatesLink($geoLinkType, xs:double($cache/@lat), xs:double($cache/@lon), $cacheName)"/>
                            <xsl:with-param name="label" select="$cacheName"/>
                        </xsl:call-template>
                        &lt;/p&gt;
                        <xsl:if test="normalize-space(*[local-name()='desc']) != ''">
                            &lt;p&gt;&lt;br/&gt;
                            &lt;b&gt;Описание точки&lt;/b&gt;&lt;br/&gt;
                            <xsl:value-of select="*[local-name()='desc']"/>
                            &lt;/p&gt;
                        </xsl:if>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:value-of select="*[local-name()='sym']"/>
                    </xsl:otherwise>
                </xsl:choose>
            </description>
            <Point>
                <coordinates>
                    <xsl:value-of select="@lon"/>,<xsl:value-of select="@lat"/>
                </coordinates>
            </Point>
        </Placemark>
    </xsl:template>

    <xsl:template name="description">
        <xsl:variable name="cacheCode" select="*[local-name()='name']"/>
        <xsl:variable name="cacheDate" select="*[local-name()='time']"/>
        <xsl:variable name="cacheName" select="concat('[', $cacheCode, '] ', *[local-name()='desc'])"/>
        <xsl:variable name="cacheWaypoints"
                      select="$inputDocuments ! key('waypointsByCacheCode', normalize-space($cacheCode), .)"/>

        <xsl:call-template name="anchor">
            <xsl:with-param name="href" select="(*[local-name()='url'])"/>
            <xsl:with-param name="label" select="$cacheName"/>
        </xsl:call-template>
        <xsl:variable name="headerContent">
            <xsl:for-each select="*[local-name()='cache']">
                <xsl:call-template name="descHeader">
                    <xsl:with-param name="cacheCode" select="$cacheCode"/>
                    <xsl:with-param name="cacheDate" select="$cacheDate"/>
                </xsl:call-template>
            </xsl:for-each>
        </xsl:variable>
        <xsl:if test="normalize-space($headerContent) != ''">
            &lt;p&gt;<xsl:value-of select="$headerContent"/>&lt;/p&gt;
        </xsl:if>
        <xsl:call-template name="outputProcessedDescription">
            <xsl:with-param name="text" select="*[local-name()='cache']/*[local-name()='long_description']"/>
        </xsl:call-template>
        <xsl:variable name="cacheUrl" select="normalize-space(*[local-name()='url'])"/>
        <xsl:if test="$cacheUrl != ''">
            <xsl:variable name="photoAlbumUrl"
                          select="concat(replace($cacheUrl, '/+$', ''), '/photos')"/>
            &lt;p&gt;
            <xsl:call-template name="anchor">
                <xsl:with-param name="href" select="$photoAlbumUrl"/>
                <xsl:with-param name="label" select="'Фотоальбом тайника'"/>
            </xsl:call-template>
            &lt;/p&gt;
        </xsl:if>
        <xsl:if test="$cacheWaypoints">
            &lt;p&gt;
            &lt;b&gt;Точки тайника&lt;/b&gt;
            &lt;/p&gt;
            &lt;ul&gt;
            <xsl:for-each-group select="$cacheWaypoints"
                                group-by="normalize-space(*[local-name()='name'])">
                &lt;li&gt;
                <xsl:variable name="waypointName" select="normalize-space(*[local-name()='name'])"/>
                <xsl:variable name="waypointLabel"
                              select="if (normalize-space(substring-after($waypointName, ':')) != '')
                                      then normalize-space(substring-after($waypointName, ':'))
                                      else $waypointName"/>
                <xsl:call-template name="anchor">
                    <xsl:with-param name="href"
                                    select="gec:coordinatesLink($geoLinkType, xs:double(@lat), xs:double(@lon), $waypointLabel)"/>
                    <xsl:with-param name="label" select="$waypointLabel"/>
                </xsl:call-template>
                &lt;/li&gt;
            </xsl:for-each-group>
            &lt;/ul&gt;
        </xsl:if>
        &lt;p&gt;
        &lt;b&gt;Записи в блокноте тайника&lt;/b&gt;
        &lt;/p&gt;
        <xsl:for-each select="*[local-name()='cache']">
            <xsl:call-template name="logs"/>
        </xsl:for-each>
    </xsl:template>

    <xsl:template name="logs">
        <xsl:choose>
            <xsl:when  test="count(*[local-name()='logs']/*[local-name()='log']) > 0">
                &lt;style&gt;
                .log { border: 1px solid; padding: 4px; margin: 4px 0; border-radius: 6px }
                .log > div { display: table; width: 100% }
                .log > div > div { display: table-cell }
                .log > div:nth-of-type(1) > div:nth-of-type(2) { text-align: right }
                .log .log-type { font-weight: bold }
                &lt;/style&gt;
                <xsl:for-each select="*[local-name()='logs']/*[local-name()='log']">
                    &lt;div class=&quot;log&quot;&gt;
                        &lt;div&gt;
                            &lt;div&gt;
                                <xsl:call-template name="outputLogType">
                                    <xsl:with-param name="type" select="*[local-name()='type']"/>
                                </xsl:call-template>
                                <xsl:text> </xsl:text>&lt;b&gt;<xsl:value-of select="*[local-name()='finder']"/>&lt;/b&gt;
                            &lt;/div&gt;
                            &lt;div&gt;
                            <xsl:call-template name="dateTime">
                                <xsl:with-param name="value" select="*[local-name()='date']"/>
                            </xsl:call-template>
                            &lt;/div&gt;
                        &lt;/div&gt;
                        &lt;div&gt;
                            &lt;div&gt;
                                <xsl:value-of select="gec:replaceCoordinates(*[local-name()='text'], $geoLinkType)"/>
                            &lt;/div&gt;
                        &lt;/div&gt;
                    &lt;/div&gt;
                </xsl:for-each>
            </xsl:when>
            <xsl:otherwise>
                Записи отсутствуют
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="outputRatingStars">
        <xsl:param name="value"/>
        <xsl:variable name="normalizedValue" select="normalize-space($value)"/>
        <xsl:choose>
            <xsl:when test="$normalizedValue castable as xs:integer">
                <xsl:variable name="filled" select="max((0, min((5, xs:integer($normalizedValue)))))"/>
                <xsl:for-each select="1 to 5">
                    <xsl:choose>
                        <xsl:when test=". &lt;= $filled">&lt;span class=&quot;gold&quot;&gt;★&lt;/span&gt;</xsl:when>
                        <xsl:otherwise>★</xsl:otherwise>
                    </xsl:choose>
                </xsl:for-each>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$value"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="descHeader">
        <xsl:param name="cacheCode"/>
        <xsl:param name="cacheDate"/>
        &lt;style&gt;
        .green { color: green }
        .peru { color: peru }
        .red { color: red }
        .grey { color: grey }
        .blue { color: blue }
        .skyblue { color: skyblue }
        .orange { color: orange }
        .saddlebrown { color: saddlebrown }
        .yellow { color: yellow }
        .gold { color: #ffd700 }
        .cache-type { font-weight: bold }
        &lt;/style&gt;
        &lt;b&gt;Тип:&lt;/b&gt;<xsl:text> </xsl:text>
        <xsl:call-template name="outputCacheType">
            <xsl:with-param name="code" select="$cacheCode"/>
            <xsl:with-param name="type" select="*[local-name()='type']"/>
        </xsl:call-template>
        &lt;br/&gt;
        &lt;b&gt;Создан:&lt;/b&gt;
        <xsl:call-template name="dateOnly">
            <xsl:with-param name="value" select="$cacheDate"/>
        </xsl:call-template>
        &lt;br/&gt;
        &lt;b&gt;Автор:&lt;/b&gt; <xsl:value-of select="*[local-name()='owner']"/>&lt;br/&gt;
        &lt;b&gt;Доступность:&lt;/b&gt;
        <xsl:call-template name="outputRatingStars">
            <xsl:with-param name="value" select="*[local-name()='difficulty']"/>
        </xsl:call-template>&lt;br/&gt;
        &lt;b&gt;Местность:&lt;/b&gt;
        <xsl:call-template name="outputRatingStars">
            <xsl:with-param name="value" select="*[local-name()='terrain']"/>
        </xsl:call-template>&lt;br/&gt;
        &lt;b&gt;Контейнер:&lt;/b&gt; <xsl:value-of select="*[local-name()='container']"/>&lt;br/&gt;
        <xsl:if test="count(*[local-name()='attributes']/*[local-name()='attribute'])>0">
            &lt;b&gt;Атрибуты:&lt;/b&gt;
            <xsl:for-each select="*[local-name()='attributes']">
                <xsl:call-template name="attributes"/>
            </xsl:for-each>
        </xsl:if>
    </xsl:template>

    <xsl:template name="attributes">
        <xsl:for-each select="*[local-name()='attribute']">
            <xsl:value-of select="."/>
            <xsl:if test="position() != last()">
                <xsl:text>, </xsl:text>
            </xsl:if>
        </xsl:for-each>
    </xsl:template>

    <xsl:template name="dateTime">
        <xsl:param name="value"/>
        <xsl:call-template name="dateOnly">
            <xsl:with-param name="value" select="$value"/>
        </xsl:call-template>
        <xsl:text> </xsl:text>
        <xsl:variable name="rawTime" select="substring-after($value, 'T')"/>
        <xsl:variable name="hour" select="substring-before($rawTime, ':')"/>
        <xsl:variable name="minute" select="substring-before(substring-after($rawTime, ':'), ':')"/>
        <xsl:variable name="second" select="substring-after(substring-after($rawTime, ':'), ':')"/>
        <xsl:value-of select="$hour"/>:<xsl:value-of select="$minute"/>:<xsl:value-of select="$second"/>
    </xsl:template>

    <xsl:template name="dateOnly">
        <xsl:param name="value"/>
        <xsl:variable name="rawDate" select="substring-before($value, 'T')"/>
        <xsl:variable name="year" select="substring-before($rawDate, '-')"/>
        <xsl:variable name="month" select="substring-before(substring-after($rawDate, '-'), '-')"/>
        <xsl:variable name="day" select="substring-after(substring-after($rawDate, '-'), '-')"/>
        <xsl:value-of select="$day"/>.<xsl:value-of select="$month"/>.<xsl:value-of select="$year"/>
    </xsl:template>

    <xsl:template name="outputProcessedDescription">
        <xsl:param name="text"/>
        <xsl:variable name="textWithPhotoList">
            <xsl:call-template name="outputAreaPhotos">
                <xsl:with-param name="text" select="$text"/>
            </xsl:call-template>
        </xsl:variable>
        <xsl:variable name="textWithCachePhotoList">
            <xsl:call-template name="outputCachePhotos">
                <xsl:with-param name="text" select="string($textWithPhotoList)"/>
            </xsl:call-template>
        </xsl:variable>
        <xsl:variable name="textWithPhotoLinks">
            <xsl:call-template name="outputOtherPhotos">
                <xsl:with-param name="text" select="string($textWithCachePhotoList)"/>
            </xsl:call-template>
        </xsl:variable>
        <xsl:variable name="normalizedText"
                select="replace(string($textWithPhotoLinks), '(https?://geocaching\.su/photos/(?:caches|areas)/)(\d{2})(\d{2})(\d*)(\.)', '$1$2/$3/$2$3$4$5')"/>
        <xsl:variable name="paragraphizedText">
            <xsl:call-template name="paragraphize">
                <xsl:with-param name="text" select="gec:replaceCoordinates($normalizedText, $geoLinkType)"/>
            </xsl:call-template>
        </xsl:variable>
        <xsl:call-template name="outputNamedParagraphs">
            <xsl:with-param name="text" select="string($paragraphizedText)"/>
        </xsl:call-template>
    </xsl:template>

    <xsl:template name="outputNamedParagraphs">
        <xsl:param name="text"/>
        <xsl:variable name="headingNames"
                      select="'Описание окружающей местности|Описание тайника|Фото тайника|Фото местности|«Виртуальный» вопрос|Традиционная часть тайника|Историческая справка'"/>
        <xsl:variable name="headingTextPattern"
                      select="concat('&lt;b&gt;\s*(?:', $headingNames, ')\s*&lt;/b&gt;')"/>
        <xsl:variable name="headingPattern"
                      select="concat('(?:&lt;a\s[^&gt;]*&gt;\s*', $headingTextPattern,
                                     '\s*&lt;/a&gt;|', $headingTextPattern, ')')"/>
        <xsl:variable name="withoutBlankLines"
                      select="replace($text, concat('((?:&lt;br\s*/?&gt;\s*)+)(', $headingPattern, ')'), '$2', 'i')"/>
        <xsl:variable name="markedText"
                      select="replace($withoutBlankLines, concat('(', $headingPattern, ')'), '@@GEC_SECTION@@$1', 'i')"/>
        <xsl:for-each select="tokenize($markedText, '@@GEC_SECTION@@')
                              [normalize-space(replace(., '&lt;br\s*/?&gt;', '')) != '']">
            <xsl:call-template name="outputSectionContent">
                <xsl:with-param name="text" select="."/>
            </xsl:call-template>
        </xsl:for-each>
    </xsl:template>

    <xsl:template name="outputSectionContent">
        <xsl:param name="text"/>
        <xsl:analyze-string select="$text"
                            regex="(&lt;(?:ol|ul|table)(?:\s[^&gt;]*)?&gt;.*?&lt;/(?:ol|ul|table)&gt;)"
                            flags="s">
            <xsl:matching-substring>
                <xsl:value-of select="regex-group(1)"/>
            </xsl:matching-substring>
            <xsl:non-matching-substring>
                <xsl:variable name="inlineText"
                              select="replace(., '\s*(?:&lt;br\s*/?&gt;\s*)+$', '')"/>
                <xsl:if test="normalize-space(replace($inlineText, '&lt;br\s*/?&gt;', '')) != ''">
                    <xsl:text>&lt;p&gt;</xsl:text>
                    <xsl:value-of select="$inlineText"/>
                    <xsl:text>&lt;/p&gt;</xsl:text>
                </xsl:if>
            </xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:function name="gec:photoAlt" as="xs:string">
        <xsl:param name="image" as="xs:string"/>
        <xsl:sequence select="if (matches($image, '\salt=&quot;[^&quot;]*&quot;'))
                              then replace($image, '^.*?\salt=&quot;([^&quot;]*)&quot;.*$', '$1', 's')
                              else ''"/>
    </xsl:function>

    <xsl:function name="gec:photoSrc" as="xs:string">
        <xsl:param name="image" as="xs:string"/>
        <xsl:sequence select="if (matches($image, '\ssrc=&quot;[^&quot;]*&quot;'))
                              then replace($image, '^.*?\ssrc=&quot;([^&quot;]*)&quot;.*$', '$1', 's')
                              else ''"/>
    </xsl:function>

    <xsl:template name="outputAreaPhotos">
        <xsl:param name="text"/>
        <xsl:analyze-string select="$text"
                            regex="(&lt;b&gt;\s*Фото местности\s*&lt;/b&gt;\s*(?:&lt;br\s*/?&gt;\s*)?)(.*?)(&lt;b&gt;|$)"
                            flags="s">
            <xsl:matching-substring>
                <xsl:value-of select="regex-group(1)"/>
                <xsl:variable name="images"
                              select="for $part in subsequence(tokenize(regex-group(2), '&lt;img'), 2)
                                      return concat('&lt;img', $part)"/>
                <xsl:if test="exists($images)">
                    <xsl:text>&lt;ul&gt;</xsl:text>
                    <xsl:for-each select="$images">
                        <xsl:variable name="image" select="."/>
                        <xsl:variable name="position" select="position()"/>
                        <xsl:variable name="alt" select="normalize-space(gec:photoAlt($image))"/>
                        <xsl:variable name="label"
                                      select="if ($alt != '')
                                              then $alt
                                              else concat('Без имени ',
                                                          count($images[position() lt $position][normalize-space(gec:photoAlt(.)) = '']) + 1)"/>
                        <xsl:text>&lt;li&gt;</xsl:text>
                        <xsl:call-template name="anchorInline">
                            <xsl:with-param name="href" select="gec:photoSrc($image)"/>
                            <xsl:with-param name="label" select="$label"/>
                        </xsl:call-template>
                        <xsl:text>&lt;/li&gt;</xsl:text>
                    </xsl:for-each>
                    <xsl:text>&lt;/ul&gt;</xsl:text>
                </xsl:if>
                <xsl:value-of select="regex-group(3)"/>
            </xsl:matching-substring>
            <xsl:non-matching-substring>
                <xsl:value-of select="."/>
            </xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:template name="outputCachePhotos">
        <xsl:param name="text"/>
        <xsl:analyze-string select="$text"
                            regex="(&lt;b&gt;\s*Фото тайника\s*&lt;/b&gt;\s*(?:&lt;br\s*/?&gt;\s*)?)(.*?)(&lt;b&gt;|$)"
                            flags="s">
            <xsl:matching-substring>
                <xsl:variable name="images"
                              select="for $part in subsequence(tokenize(regex-group(2), '&lt;img'), 2)
                                      return concat('&lt;img', $part)"/>
                <xsl:choose>
                    <xsl:when test="exists($images)">
                        <xsl:call-template name="anchorInline">
                            <xsl:with-param name="href" select="gec:photoSrc($images[1])"/>
                            <xsl:with-param name="label" select="'&lt;b&gt;Фото тайника&lt;/b&gt;'"/>
                        </xsl:call-template>
                        <xsl:if test="count($images) gt 1">
                            <xsl:text>&lt;ul&gt;</xsl:text>
                            <xsl:for-each select="subsequence($images, 2)">
                                <xsl:variable name="image" select="."/>
                                <xsl:variable name="alt" select="normalize-space(gec:photoAlt($image))"/>
                                <xsl:variable name="label"
                                              select="if ($alt != '') then $alt else 'Фото тайника'"/>
                                <xsl:text>&lt;li&gt;</xsl:text>
                                <xsl:call-template name="anchorInline">
                                    <xsl:with-param name="href" select="gec:photoSrc($image)"/>
                                    <xsl:with-param name="label" select="$label"/>
                                </xsl:call-template>
                                <xsl:text>&lt;/li&gt;</xsl:text>
                            </xsl:for-each>
                            <xsl:text>&lt;/ul&gt;</xsl:text>
                        </xsl:if>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:value-of select="regex-group(1)"/>
                        <xsl:value-of select="regex-group(2)"/>
                    </xsl:otherwise>
                </xsl:choose>
                <xsl:value-of select="regex-group(3)"/>
            </xsl:matching-substring>
            <xsl:non-matching-substring>
                <xsl:value-of select="."/>
            </xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:template name="outputOtherPhotos">
        <xsl:param name="text"/>
        <xsl:analyze-string select="$text"
                            regex="&lt;img[^&gt;]*src=&quot;[^&quot;]*/photos/[^&quot;]*&quot;[^&gt;]*&gt;">
            <xsl:matching-substring>
                <xsl:variable name="image" select="regex-group(0)"/>
                <xsl:variable name="alt" select="normalize-space(gec:photoAlt($image))"/>
                <xsl:variable name="label" select="if ($alt != '') then $alt else 'Фото тайника'"/>
                <xsl:call-template name="anchorInline">
                    <xsl:with-param name="href" select="gec:photoSrc($image)"/>
                    <xsl:with-param name="label" select="$label"/>
                </xsl:call-template>
                <xsl:text>&lt;br/&gt;</xsl:text>
            </xsl:matching-substring>
            <xsl:non-matching-substring>
                <xsl:value-of select="."/>
            </xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:template name="paragraphize">
        <xsl:param name="text"/>
        <xsl:analyze-string select="$text"
                            regex="(&lt;(?:ol|ul|table)(?:\s[^&gt;]*)?&gt;.*?&lt;/(?:ol|ul|table)&gt;)|((?:\r?\n)+)(&lt;br(?:\s[^&gt;]*)?&gt;)|((?:\r?\n)+)"
                            flags="s">
            <xsl:matching-substring>
                <xsl:choose>
                    <xsl:when test="regex-group(1)">
                        <xsl:value-of select="regex-group(1)"/>
                    </xsl:when>
                    <xsl:when test="regex-group(3)">
                        <!-- newline before &lt;br&gt;: line break is already provided by markup -->
                        <xsl:value-of select="regex-group(3)"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:text>&lt;br /&gt;&lt;br /&gt;</xsl:text>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:matching-substring>
            <xsl:non-matching-substring>
                <xsl:value-of select="."/>
            </xsl:non-matching-substring>
        </xsl:analyze-string>
    </xsl:template>

    <xsl:template name="outputLogType">
        <xsl:param name="type"/>
        <xsl:choose>
            <xsl:when test="$type='Found it'">
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'green'"/>
                    <xsl:with-param name="label" select="'&#10004;'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="$type='Restored'">
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'green'"/>
                    <xsl:with-param name="label" select="'&#9873;'"/>
                </xsl:call-template>
            </xsl:when>
                <xsl:when test="$type='Creator''s Check'">
                    <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'green'"/>
                    <xsl:with-param name="label" select="'&#128076;'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="$type='Visited'">
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'grey'"/>
                    <xsl:with-param name="label" select="'&#128099;'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="$type='Write note'">
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'grey'"/>
                    <xsl:with-param name="label" select="'&#128394;'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="$type='Didn''t find it'">
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'red'"/>
                    <xsl:with-param name="label" select="'&#10006;'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
                <xsl:call-template name="logTypeSpan">
                    <xsl:with-param name="color" select="'red'"/>
                    <xsl:with-param name="label" select="concat('[', $type, ']')"/>
                </xsl:call-template>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="logTypeSpan">
        <xsl:param name="color"/>
        <xsl:param name="label"/>
        &lt;span class="log-type <xsl:value-of select="$color"/>"&gt;<xsl:value-of select="$label"/>&lt;/span&gt;
    </xsl:template>

    <xsl:template name="cacheTypeKmlColor">
        <xsl:param name="code"/>
        <!-- KML colors use the aabbggrr format -->
        <xsl:choose>
            <xsl:when test="starts-with($code, 'TR')">ff3F85CD</xsl:when>
            <xsl:when test="starts-with($code, 'MS')">ff008000</xsl:when>
            <xsl:when test="starts-with($code, 'LT')">ffFF0000</xsl:when>
            <xsl:when test="starts-with($code, 'VI')">ff00A5FF</xsl:when>
            <xsl:when test="starts-with($code, 'MV')">ff808080</xsl:when>
            <xsl:when test="starts-with($code, 'LV')">ff13458B</xsl:when>
            <xsl:when test="starts-with($code, 'EV')">ffEBCE87</xsl:when>
            <xsl:when test="starts-with($code, 'CT')">ff00FFFF</xsl:when>
            <xsl:otherwise>ff0000FF</xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="outputCacheType">
        <xsl:param name="code"/>
        <xsl:param name="type"/>
        <xsl:choose>
            <xsl:when test="starts-with($code, 'TR')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'peru'"/>
                    <xsl:with-param name="label" select="'Традиционный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'MS')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'green'"/>
                    <xsl:with-param name="label" select="'Пошаговый традиционный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'LT')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'blue'"/>
                    <xsl:with-param name="label" select="'Логический традиционный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'VI')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'orange'"/>
                    <xsl:with-param name="label" select="'Виртуальный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'MV')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'grey'"/>
                    <xsl:with-param name="label" select="'Пошаговый виртуальный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'LV')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'saddlebrown'"/>
                    <xsl:with-param name="label" select="'Логический виртуальный'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'EV')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'skyblue'"/>
                    <xsl:with-param name="label" select="'Встреча'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:when test="starts-with($code, 'CT')">
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'yellow'"/>
                    <xsl:with-param name="label" select="'Конкрус'"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
                <xsl:call-template name="cacheTypeSpan">
                    <xsl:with-param name="color" select="'red'"/>
                    <xsl:with-param name="label" select="$type"/>
                </xsl:call-template>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="cacheTypeSpan">
        <xsl:param name="color"/>
        <xsl:param name="label"/>
        &lt;span class="cache-type <xsl:value-of select="$color"/>"&gt;<xsl:value-of select="$label"/>&lt;/span&gt;
    </xsl:template>

    <xsl:template name="anchor">
        <xsl:param name="href"/>
        <xsl:param name="label"/>
        &lt;a href=&quot;<xsl:value-of select="$href"/>&quot;&gt;<xsl:value-of select="$label"/>&lt;/a&gt;
    </xsl:template>

    <xsl:template name="anchorInline">
        <xsl:param name="href"/>
        <xsl:param name="label"/>
        <xsl:value-of select="concat('&lt;a href=&quot;', $href, '&quot;&gt;', $label, '&lt;/a&gt;')"/>
    </xsl:template>

</xsl:stylesheet>