*** Settings ***
Resource         communclaudejenkins.resource
Suite Setup      Ouvrir Le Navigateur Et Accéder A La Page d'Accueil
Suite Teardown   Fermer Le Navigateur
Test Setup       Revenir A La Page d'Accueil Sans Session

*** Test Cases ***
Le Tableau de Bord Doit Etre Visible Après Une Connexion Réussie
    Effectuer Une Connexion Réussie
    Vérifier Que Le Tableau De Bord Est Visible
    [Teardown]    Run Keyword And Ignore Error    Se Déconnecter

Le lien de Connexion Devrait Etre Visible Après Une Déconnexion Réussie
    Effectuer Une Connexion Réussie
    Vérifier Que Le Tableau De Bord Est Visible
    Se Déconnecter

*** Keywords ***
Effectuer Une Connexion Réussie
    Accéder A La Page De Connexion
    Entrer Le Nom D'Utilisateur    ${UTILISATEUR VALIDE}
    Entrer Le Mot De Passe    ${MOT DE PASSE VALIDE}
    Soumettre Le Formulaire De Connexion

Vérifier Que Le Tableau De Bord Est Visible
    Wait Until Element Is Not Visible    ${CHAMP NOM UTILISATEUR}
    Wait Until Keyword Succeeds    30s    1s    Title Should Be    ${TITRE TABLEAU DE BORD}

Se Déconnecter
    Wait Until Element Is Visible    ${LIEN SE DECONNECTER}
    # Le clic est parfois sans effet : on réessaie.
    Wait Until Keyword Succeeds    3x    2s    Cliquer Sur Se Déconnecter Et Vérifier

Cliquer Sur Se Déconnecter Et Vérifier
    ${visible}=    Run Keyword And Return Status    Element Should Be Visible    ${LIEN SE DECONNECTER}
    IF    ${visible}
        Click Element    ${LIEN SE DECONNECTER}
    END
    Wait Until Element Is Not Visible    ${LIEN SE DECONNECTER}    timeout=5s
    Wait Until Element Is Visible    ${LIEN SE CONNECTER}    timeout=10s
