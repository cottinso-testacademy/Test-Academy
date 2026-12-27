*** Settings ***  
Resource    communclaudejenkins.resource
Test Teardown    Fermer Le Navigateur

*** Test Cases ***
Le Tableau de Bord Doit Etre Visible Après Une Connexion Réussie
    [Setup]    Effectuer Une Connexion Réussie
    Vérifier Que Le Tableau De Bord Est Visible
    [Teardown]    Déconnexion Puis Fermeture

Le lien de Connexion Devrait Etre Visible Après Une Déconnexion Réussie
    [Setup]    Effectuer Une Connexion Réussie
    Vérifier Que Le Tableau De Bord Est Visible
    Se Déconnecter
    Vérifier Que Le Lien De Connexion Est Visible

*** Keywords ***
Effectuer Une Connexion Réussie
    Ouvrir Le Navigateur Et Accéder A La Page d'Accueil
    Accéder A La Page De Connexion
    Entrer Le Nom D'Utilisateur    ${UTILISATEUR VALIDE}
    Entrer Le Mot De Passe      ${MOT DE PASSE VALIDE}
    Soumettre Le Formulaire De Connexion

Effectuer Une Déconnexion Réussie
    Se Déconnecter
    Vérifier Que Le Lien De Connexion Est Visible

Vérifier Que Le Tableau De Bord Est Visible
    Wait Until Element Is Not Visible    ${CHAMP NOM UTILISATEUR} 
    Title Should Be    ${TITRE TABLEAU DE BORD}

Se Déconnecter
    Wait Until Element Is Visible    ${LIEN SE DECONNECTER} 
    Click Element     ${LIEN SE DECONNECTER} 

Vérifier Que Le Lien De Connexion Est Visible
    Wait Until Element Is Not Visible    ${LIEN SE DECONNECTER}    
    Element Should Be Visible   ${LIEN SE CONNECTER} 
