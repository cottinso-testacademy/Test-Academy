*** Settings ***
Documentation     Mots-clés et variables communs aux tests Homey (Robot Framework).
Library           SeleniumLibrary    timeout=30s
Library           Process
Library           String


*** Variables ***
# ---------- Serveur et navigateur ----------
${SERVEUR}                              livraison3.testacademy.fr
${HOMEY URL}                            http://${SERVEUR}/
${NAVIGATEUR}                           chrome
${CHROME_EXE}                           C:/Program Files/Google/Chrome/Application/chrome.exe
${PROFIL}                               C:/temp/profil_robot

# ---------- Connexion ----------
${LIEN SE CONNECTER}                    xpath=//a[contains(text(),'Se connecter')]
${LIEN SE DECONNECTER}                  xpath=(//a[contains(text(),'Se déconnecter')])[3]
${UTILISATEUR VALIDE}                   robot
${MOT DE PASSE VALIDE}                  robot
${UTILISATEUR NON VALIDE}               nonvalide
${MOT DE PASSE NON VALIDE}              nonvalide
${CHAMP NOM UTILISATEUR}                css=#modal-login .form-group:nth-child(1) > .form-control
${CHAMP MOT DE PASSE UTILISATEUR}       css=.form-group:nth-child(2) > .password-input-2
${BOUTON VALIDER}                       xpath=(//button[@type='submit'])[5]
${ESPACE POUR AFFICHER LES ERREURS}     css=#modal-login .error
${TITRE TABLEAU DE BORD}                Tableau de bord - Livraison 3

# ---------- Contacter l'hôte : recherche et accès à l'annonce (source : .side) ----------
${BOUTON CHERCHER ACCUEIL}              css=.search-button > .btn-primary:nth-child(1)
${PREMIERE ANNONCE RESULTATS}           css=.infobox_trigger:nth-child(1) .hover-effect
${DEUXIEME ANNONCE RESULTATS}           css=.item-wrap:nth-child(2) .hover-effect
${TITRE PAGE ANNONCE}                   Beautiful Cove - Livraison 3

# ---------- Contacter l'hôte : ouverture de la fenêtre (sources : .side + form_contact_html.html) ----------
${BOUTON CONTACTER HOTE LATERAL}        css=.btn-full-width:nth-child(2)
${LIEN CONTACTER HOTE SECTION HOTE}     css=a[data-target='#modal-contact-host']
${MODALE CONTACTER HOTE}                id=modal-contact-host
${TITRE MODALE CONTACTER HOTE}          css=#modal-contact-host .modal-title
${BOUTON FERMER MODALE CONTACTER HOTE}  css=#modal-contact-host .close

# ---------- Contacter l'hôte : formulaire (sources : .side + form_contact_html.html) ----------
${CHAMP NOM CONTACT}                    name=name
${CHAMP EMAIL CONTACT}                  xpath=//input[@name='email']
${CHAMP TELEPHONE CONTACT}              name=phone
${CHAMP MESSAGE CONTACT}                name=message
${ZONE MESSAGES CONTACT}                css=#modal-contact-host .homey_contact_messages
${BOUTON SOUMETTRE CONTACT}             css=.contact_listing_host

# ---------- Contacter l'hôte : données de test (source : .side) ----------
${NOM CONTACT}                          sophie
${EMAIL CONTACT}                        sophie@test.com
${TELEPHONE CONTACT}                    0607050403
${MESSAGE CONTACT}                      message de test

# ---------- Contacter l'hôte : textes attendus (source : form_contact_html.html) ----------
${TEXTE TITRE MODALE CONTACTER HOTE}    Contactez l'hôte
${TEXTE BOUTON SOUMETTRE CONTACT}       Soumettre
${PLACEHOLDER NOM CONTACT}              Nom
${PLACEHOLDER EMAIL CONTACT}            Email
${PLACEHOLDER TELEPHONE CONTACT}        Téléphone
${PLACEHOLDER MESSAGE CONTACT}          Message
${TEXTE MESSAGE ENVOI REUSSI}           Email Sent Successfully!

# ---------- Contacter l'hôte : libellés des accès et donnée invalide (source : form_contact_html.html) ----------
${TEXTE BOUTON CONTACTER HOTE LATERAL}  Contactez l'hôte
${TEXTE LIEN CONTACTER HOTE SECTION HOTE}  Contacter l'hôte
${EMAIL CONTACT NON VALIDE}             sophie


*** Keywords ***
# ==========================================================
# Navigateur : fermeture et ouverture
# ==========================================================

Fermer Le Navigateur
    [Documentation]    Ferme Selenium, puis les Chrome du robot (profil_robot) sans toucher aux autres fenêtres.
    Run Keyword And Ignore Error    Close All Browsers
    # Fermeture propre d'abord (évite la bulle « Restaurer les pages ? »), puis on force ce qui reste.
    Run Keyword And Ignore Error    Run Process    powershell    -NoProfile    -Command
    ...    Get-CimInstance Win32_Process -Filter "Name\='chrome.exe'" | Where-Object { $_.CommandLine -like '*profil_robot*' -and $_.CommandLine -notlike '*--type\=*' } | ForEach-Object { (Get-Process -Id $_.ProcessId).CloseMainWindow() | Out-Null }; Start-Sleep -Seconds 3; Get-CimInstance Win32_Process -Filter "Name\='chrome.exe'" | Where-Object { $_.CommandLine -like '*profil_robot*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; Stop-Process -Name chromedriver -Force -ErrorAction SilentlyContinue
    Run Keyword And Ignore Error    Wait Until Keyword Succeeds    10s    1s    Le Port 9222 Doit Etre Libre
    Run Keyword And Ignore Error    Run Process    powershell    -NoProfile    -Command
    ...    Stop-Process -Name geckodriver -Force -ErrorAction SilentlyContinue
    Sleep    1s

Le Port 9222 Doit Etre Libre
    ${r}=    Run Process    powershell    -NoProfile    -Command
    ...    if (Get-NetTCPConnection -LocalPort 9222 -State Listen -ErrorAction SilentlyContinue) { exit 1 } else { exit 0 }
    Should Be Equal As Integers    ${r.rc}    0

Déconnexion Puis Fermeture
    [Documentation]    Se déconnecte (erreur ignorée) puis ferme toujours le navigateur.
    Run Keyword And Ignore Error    Effectuer Une Déconnexion Réussie
    Fermer Le Navigateur

Ouvrir Le Navigateur Et Accéder A La Page d'Accueil
    [Documentation]    Repart d'un état propre, ouvre Chrome (mode debug) ou Firefox, puis va sur Homey.
    Fermer Le Navigateur
    ${nav}=    Convert To Lower Case    ${NAVIGATEUR}
    IF    '${nav}' in ['chrome', 'googlechrome', 'gc']
        Start Process    ${CHROME_EXE}
        ...    --remote-debugging-port\=9222
        ...    --user-data-dir\=${PROFIL}
        ...    --disable-session-crashed-bubble
        ...    --hide-crash-restore-bubble
        ...    --no-first-run
        ...    --no-default-browser-check
        Sleep    1s
        Open Browser    browser=chrome
        ...    options=add_experimental_option("debuggerAddress", "localhost:9222")
    ELSE IF    '${nav}' in ['firefox', 'ff']
        Open Browser    browser=${NAVIGATEUR}
        ...    options=set_preference("dom.security.https_only_mode", False);set_capability("acceptInsecureCerts", True)
    ELSE
        Open Browser    browser=${NAVIGATEUR}
    END
    Maximize Browser Window
    Go To    ${HOMEY URL}

Revenir A La Page d'Accueil Sans Session
    [Documentation]    Efface les cookies (déconnecte) et recharge l'accueil sans fermer Chrome.
    Delete All Cookies
    Go To    ${HOMEY URL}


# ==========================================================
# Connexion
# ==========================================================

Accéder A La Page De Connexion
    Wait Until Element Is Visible    ${LIEN SE CONNECTER}
    # Le clic arrive parfois avant que le JavaScript de la page soit prêt : on réessaie.
    Wait Until Keyword Succeeds    5x    2s    Ouvrir La Modale De Connexion

Ouvrir La Modale De Connexion
    Execute Javascript    window.scrollTo(0, 0)
    Click Element    ${LIEN SE CONNECTER}
    Wait Until Element Is Visible    ${CHAMP NOM UTILISATEUR}    timeout=5s

Entrer Le Nom D'Utilisateur
    [Arguments]    ${nom_utilisateur}
    Wait Until Element Is Visible    ${CHAMP NOM UTILISATEUR}
    Click Element    ${CHAMP NOM UTILISATEUR}
    Input Text    ${CHAMP NOM UTILISATEUR}    ${nom_utilisateur}

Entrer Le Mot De Passe
    [Arguments]    ${mot_de_passe}
    Click Element    ${CHAMP MOT DE PASSE UTILISATEUR}
    Input Password    ${CHAMP MOT DE PASSE UTILISATEUR}    ${mot_de_passe}

Soumettre Le Formulaire De Connexion
    Click Element    ${BOUTON VALIDER}


# ==========================================================
# Contacter l'hôte
# ==========================================================

Lancer Une Recherche D'Annonces
    Wait Until Element Is Visible    ${BOUTON CHERCHER ACCUEIL}
    Click Element    ${BOUTON CHERCHER ACCUEIL}

Ouvrir La Première Annonce Des Résultats
    Wait Until Element Is Visible    ${PREMIERE ANNONCE RESULTATS}
    Click Element    ${PREMIERE ANNONCE RESULTATS}

Ouvrir La Fenêtre De Contact De L'Hôte Avec Le Bouton Latéral
    Wait Until Element Is Visible    ${BOUTON CONTACTER HOTE LATERAL}
    Click Element    ${BOUTON CONTACTER HOTE LATERAL}

Ouvrir La Fenêtre De Contact De L'Hôte Avec Le Lien De La Section Hôte
    Scroll Element Into View    ${LIEN CONTACTER HOTE SECTION HOTE}
    Wait Until Element Is Visible    ${LIEN CONTACTER HOTE SECTION HOTE}
    Click Element    ${LIEN CONTACTER HOTE SECTION HOTE}

Fermer La Fenêtre De Contact De L'Hôte
    Wait Until Element Is Visible    ${BOUTON FERMER MODALE CONTACTER HOTE}
    Click Element    ${BOUTON FERMER MODALE CONTACTER HOTE}

Entrer Le Nom Du Contact
    [Arguments]    ${nom}
    Wait Until Element Is Visible    ${CHAMP NOM CONTACT}
    Click Element    ${CHAMP NOM CONTACT}
    Input Text    ${CHAMP NOM CONTACT}    ${nom}

Entrer L'Email Du Contact
    [Arguments]    ${email}
    Wait Until Element Is Visible    ${CHAMP EMAIL CONTACT}
    Click Element    ${CHAMP EMAIL CONTACT}
    Input Text    ${CHAMP EMAIL CONTACT}    ${email}

Entrer Le Téléphone Du Contact
    [Arguments]    ${telephone}
    Click Element    ${CHAMP TELEPHONE CONTACT}
    Input Text    ${CHAMP TELEPHONE CONTACT}    ${telephone}

Entrer Le Message Du Contact
    [Arguments]    ${message}
    Click Element    ${CHAMP MESSAGE CONTACT}
    Input Text    ${CHAMP MESSAGE CONTACT}    ${message}

Soumettre Le Formulaire De Contact
    Click Element    ${BOUTON SOUMETTRE CONTACT}
