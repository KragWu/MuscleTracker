# Politique de sécurité

## Versions maintenues

Seule la **dernière version publiée** de MuscleTracker reçoit des correctifs de sécurité. Les versions antérieures ne sont pas maintenues : il faut mettre à jour vers la dernière version.

## Signaler une faille

Merci de **ne pas ouvrir d'issue publique** pour signaler une faille de sécurité : elle serait visible de tout le monde avant correction.

Utilisez le signalement privé de GitHub :

1. Ouvrez l'onglet **Sécurité** du dépôt.
2. Cliquez sur **Report a vulnerability** (signalement privé).
3. Décrivez le problème : composant concerné, étapes pour le reproduire, impact estimé.

Le signalement privé ne sera disponible qu'une fois activé dans les paramètres du dépôt par le propriétaire. Tant qu'il ne l'est pas, prévenez le mainteneur du dépôt par un autre moyen de contact convenu avec lui.

Nous accusons réception dans les meilleurs délais et tenons la personne informée de l'avancement de la correction.

## Secrets et données sensibles

- Ne commitez jamais de clé d'API, de mot de passe, de jeton ni de fichier `.env`. Le fichier `.env.example` ne contient que les noms des variables, sans valeur.
- Les fichiers d'exemple de montres (`local-data/`) sont ignorés par Git et ne doivent jamais être publiés.
- Si vous avez exposé un secret par erreur, considérez-le comme compromis : révoquez-le immédiatement, puis signalez-le comme une faille.

## Protections du dépôt

L'analyse des secrets et la protection à la poussée doivent être activées par le propriétaire du dépôt. Leur état et leur source de vérification sont consignés dans la documentation du dépôt lorsque le constat est fait.
