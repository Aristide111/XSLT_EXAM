<?xml version="1.0" encoding="UTF-8"?>


<xsl:stylesheet
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    xpath-default-namespace="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="tei"
    version="2.0">

    <!-- permet de définir la sortie de la transformation en html -->
    <xsl:output method="html" indent="yes" encoding="UTF-8"/>

    <!-- valeurs fixes : chemin vers le dossier de sortie et le css  -->
    <xsl:variable name="sortie" select="'sortie/'"/>
    <xsl:variable name="css" select="'../louvre.css'"/>


    <!-- <header> global réinjecté dans les autres pages -->
    <xsl:variable name="header">
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <link rel="stylesheet" type="text/css" href="{$css}"/>
    </xsl:variable>

    <!-- <footer> global réinjecté dans les autres pages -->

    <xsl:variable name="footer">
        <footer>
            <p>Exposition du Louvre, 1802, réactions de la presse — Aristide Curtelin
                École nationale des chartes, M2 TNAH</p>
        </footer>
    </xsl:variable>

    <!-- création de la page d'index  -->

    <xsl:template match="/">
        <!-- sortie en tant que index.html -->
        <xsl:result-document href="{concat($sortie, 'index.html')}"
            method="html" indent="yes">
            <html lang="fr">
                <!--contenu de la page-->
                <head>
                    <!--injection du header-->
                    <xsl:copy-of select="$header"/>
                    <title> Exposition du Louvre, 1802, réactions de la presse </title>
                </head>
<!-- ajout du css de l'index -->
                <body class="index">
                    <header>
                        <h1> Expostion du Louvre, 1802 </h1>
                        <!-- utilisation de la fonction count sur les différents éléments du corpus pour afficher leur nombre -->
                        <p><xsl:value-of select="count(/teiCorpus/TEI)"/> réactions de la presse contemporaine </p>
                    </header>

                    <main>
                        <section>
                            <p>
                                Ce projet d'édition numérique porte sur la réception médiatique des œuvres d'art saisies en Italie 
                                lors de la seconde campagne napoléonienne (1799-1801). Ces prises de guerre, transférées à Paris, 
                                ont été intégrées aux collections nationales et présentées au public lors d'une exposition majeure 
                                en 1802 au Muséum central des Arts (actuel Musée du Louvre).
                                
                                Le site s'appuie sur l'encodage de trois titres de presse de l'époque pour analyser les 
                                réactions suscitées par cet événement :
                                
                                Le Journal des Débats, propose une analyse de la disposition des œuvres dans les galeries, avec un intérêt particulier pour les grands formats de Paul Véronèse (Les Noces de Cana, Le Repas chez Levi).
                                
                                Le Journal du Publiciste, documente précisément les opérations de restauration et de transposition (du bois vers la toile) effectuées par l'administration sur des chefs-d'œuvre comme Le Martyre de Saint Pierre du Titien ou la Vierge au Donataire de Raphaël.
                                
                                Le Journal des Arts, apporte un éclairage sur l'état de conservation des envois d'Italie et sur l'activité de l'administration du musée face à l'arrivée de ces nouvelles collections.
                            </p>
                        </section>
                        <ul class="catalogue-list">
                            <!-- Boucle for each sur chaque enfant pour la barre de navigation -->
                            <xsl:for-each select="/teiCorpus/TEI">
                                <xsl:sort select="teiHeader/fileDesc/titleStmt/title[1]"/>
                                <xsl:variable name="titre" select="teiHeader/fileDesc/titleStmt/title[1]"/>
                                <li>
                                    <a href="{concat($titre, '.html')}">
                                        <xsl:value-of select="$titre"/>
                                    </a>
                                </li>
                            </xsl:for-each>
                        </ul>
                    </main>
                <!--injection du footer-->
                    <xsl:copy-of select="$footer"/>
                </body>
            </html>
        </xsl:result-document>
        <xsl:apply-templates select="/teiCorpus/TEI"/>
    </xsl:template>

    <!-- création de la page pour chaque texte -->

    <xsl:template match="teiCorpus/TEI">
        <xsl:variable name="titre_page"
            select="teiHeader/fileDesc/titleStmt/title[1]"/>
        <xsl:result-document href="{concat($sortie, $titre_page, '.html')}"
            method="html" indent="yes">
            <html lang="fr">
                <head>
                    <xsl:copy-of select="$header"/>
                    <title><xsl:value-of select="$titre_page"/></title>
                </head>
                <body>
                    <header>
                        <!-- lien de retour a l'index -->
                        <nav><a href="index.html"> Accueil</a></nav>
                        <h1><xsl:value-of select="$titre_page"/></h1>
                    </header>
                    <!-- première section avec les métadonnées -->
                    <main>
                        <section class="metadata">
                            <h2>Métadonnées</h2>
                            <p><strong>Lieu : </strong>
                                <xsl:value-of select=".//repository"/>
                            </p>
                            <!-- Identifiant ARK et lien vers la page Gallica + otherwise en cas d'absence (théorique) -->
                            <p><strong>Source numérique : </strong>
                                <xsl:choose>
                                    <xsl:when test=".//idno[@type='ark']">
                                        <a href="{concat('https://gallica.bnf.fr/', .//idno[@type='ark'])}">
                                            Gallica
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <em>Document non disponible en ligne, merci de vous adresser au département des manuscrits de la BNF </em>  
                                        <a href="https://www.bnf.fr/fr/venir-au-departement-des-manuscrits">
                                            [Site du département des manuscrits]
                                        </a> 
                                    </xsl:otherwise>
                                </xsl:choose>
                            </p>
                            <!-- count pour avoir le nombre de pages -->
                            <p><strong>Nombre de pages : </strong>
                                <xsl:value-of select="count(.//pb)"/>
                            </p>
                        </section>
                        <!--transcription du texte-->
                        <article class="content">
                            <xsl:apply-templates select="text/body"/>
                        </article>
                    </main>
                    <xsl:copy-of select="$footer"/>
                </body>
            </html>
        </xsl:result-document>
    </xsl:template>

   <!--ajouts de couleurs pour différencier les éléments importants personne, lieu et oeuvres d'art-->
    <xsl:template match="body/div">
        <section class="journal-section">
            <xsl:apply-templates/>
        </section>
    </xsl:template>
    <xsl:template match="persName">
        <span class="person" style="color: #2c3e50; font-weight: bold;"><xsl:apply-templates/></span>
    </xsl:template>
    <xsl:template match="placeName">
        <span class="place" style="color: #27ae60;"><xsl:apply-templates/></span>
    </xsl:template>
    <xsl:template match="objectName">
        <span class="object" style="color: #e67e22; font-style: italic;"><xsl:apply-templates/></span>
    </xsl:template>

    <!-- Numérotation des sauts de page de la transcription avec xsl:number pour plus de lisibilité-->
    <xsl:template match="pb">
        <div class="page-break">
            <hr/>
            <span class="page-label">
                <xsl:text>Page </xsl:text>
                <xsl:number count="pb" level="any" format="1"/>
                <xsl:if test="@n">
                    <xsl:text> (f. </xsl:text>
                    <xsl:value-of select="@n"/>
                    <xsl:text>)</xsl:text>
                </xsl:if>
            </span>
        </div>
    </xsl:template>
</xsl:stylesheet> 