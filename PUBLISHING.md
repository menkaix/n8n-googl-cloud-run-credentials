# Guide de Publication sur npm

Ce guide explique comment publier le package **n8n-credentials-google-identity-token** sur npm en tant que community node.

## 📋 Prérequis

Avant de publier, assurez-vous d'avoir :

1. ✅ Un compte npm (créer sur [npmjs.com](https://www.npmjs.com/signup))
2. ✅ npm CLI installé (version 9.0+)
3. ✅ Accès en écriture au repository GitHub
4. ✅ Tous les tests passent
5. ✅ Le build fonctionne sans erreur

---

## 🚀 Étapes de Publication

### 1. Connexion à npm

```bash
# Se connecter à npm
npm login

# Vérifier que vous êtes connecté
npm whoami
```

### 2. Vérifier le package

Avant de publier, vérifiez le contenu du package :

```bash
# Voir ce qui sera inclus dans le package
npm pack --dry-run

# Ou créer un tarball pour inspection
npm pack
```

Vérifiez que le tarball contient :
- ✅ `dist/` (fichiers compilés JS)
- ✅ `README.md`
- ✅ `LICENSE`
- ✅ `package.json`
- ❌ Pas de fichiers `.ts` source (sauf .d.ts)
- ❌ Pas de `node_modules/`
- ❌ Pas de fichiers de développement

### 3. Mettre à jour la version

Suivez le versioning sémantique (SemVer) :

```bash
# Pour un patch (bug fix) : 1.0.0 → 1.0.1
npm version patch

# Pour une fonctionnalité mineure : 1.0.0 → 1.1.0
npm version minor

# Pour un changement majeur (breaking change) : 1.0.0 → 2.0.0
npm version major
```

Ou éditez manuellement `package.json` :

```json
{
  "version": "1.0.1"
}
```

### 4. Construire le package

```bash
# Build complet
npm run build

# Vérifier que dist/ est créé
ls -la dist/
```

Vous devriez voir :
```
dist/
├── index.js
├── credentials/
    ├── GoogleCloudIdentityToken.credentials.js
    ├── GoogleCloudIdentityToken.credentials.d.ts
    ├── GoogleCloudIdentityToken.credentials.v2.js
    └── GoogleCloudIdentityToken.credentials.v2.d.ts
```

### 5. Tester localement (optionnel mais recommandé)

Testez votre package avant de publier :

```bash
# Créer un lien symbolique local
npm link

# Dans un autre projet n8n local
cd /path/to/your/n8n
npm link n8n-credentials-google-identity-token

# Tester que ça fonctionne
n8n start
```

### 6. Publier sur npm

#### Publication publique (recommandé)

```bash
npm publish --access public
```

#### Publication avec tag (pour versions beta/alpha)

```bash
# Version beta
npm version prerelease --preid=beta
npm publish --tag beta --access public

# Version alpha
npm version prerelease --preid=alpha
npm publish --tag alpha --access public
```

### 7. Vérifier la publication

1. **Sur npmjs.com** :
   - Allez sur https://www.npmjs.com/package/n8n-credentials-google-identity-token
   - Vérifiez que la version est correcte
   - Vérifiez que le README s'affiche correctement

2. **Via CLI** :
   ```bash
   npm view n8n-credentials-google-identity-token
   ```

3. **Installation test** :
   ```bash
   # Créer un dossier temporaire
   mkdir /tmp/test-install
   cd /tmp/test-install

   # Installer le package
   npm install n8n-credentials-google-identity-token

   # Vérifier l'installation
   ls node_modules/n8n-credentials-google-identity-token/
   ```

---

## 🔄 Workflow Complet

Voici le workflow complet pour publier une nouvelle version :

```bash
# 1. S'assurer d'être sur la branche main
git checkout main
git pull origin main

# 2. Mettre à jour les dépendances si nécessaire
npm install

# 3. Build et test
npm run build
# Tester manuellement dans n8n si possible

# 4. Commiter les changements
git add .
git commit -m "chore: prepare release v1.0.1"

# 5. Incrémenter la version
npm version patch  # ou minor, ou major

# 6. Push les changements et le tag
git push origin main --tags

# 7. Publier sur npm
npm publish --access public

# 8. Créer une release sur GitHub (optionnel)
gh release create v1.0.1 \
  --title "Release v1.0.1" \
  --notes "### Changes\n- Bug fixes\n- Documentation updates"
```

---

## 📝 Checklist Avant Publication

Avant chaque publication, vérifiez :

- [ ] Le build passe sans erreur (`npm run build`)
- [ ] Les fichiers TypeScript compilent correctement
- [ ] Le `package.json` a la bonne version
- [ ] Le `README.md` est à jour
- [ ] Le `CHANGELOG.md` est mis à jour (si vous en avez un)
- [ ] Tous les fichiers sensibles sont dans `.npmignore`
- [ ] Le LICENSE est présent
- [ ] Les URLs du repository sont correctes dans `package.json`
- [ ] Les keywords sont pertinents
- [ ] La description est claire

---

## 🔧 Dépannage

### Erreur "You must be logged in to publish packages"

```bash
# Se reconnecter
npm logout
npm login
```

### Erreur "Package name already exists"

Le nom `n8n-credentials-google-identity-token` doit être unique. Si quelqu'un l'a déjà pris :
- Choisissez un autre nom (ex: `n8n-credentials-gcp-identity-token`)
- Demandez à npm de vous transférer le package si non utilisé

### Erreur "You do not have permission to publish"

Vérifiez que :
- Vous êtes connecté au bon compte npm
- Le package n'appartient pas à une organisation dont vous n'êtes pas membre
- Votre compte a vérifié son email

### Le package est publié mais ne fonctionne pas dans n8n

1. Vérifiez que `dist/` contient les fichiers compilés
2. Vérifiez que `package.json` a la bonne section `n8n`
3. Testez l'installation localement
4. Redémarrez complètement n8n après installation

---

## 📊 Après Publication

### 1. Créer une GitHub Release

```bash
# Avec gh CLI
gh release create v1.0.1 \
  --title "Release v1.0.1" \
  --notes "See CHANGELOG.md for details"

# Ou manuellement sur GitHub
# https://github.com/menkaix/n8n-google-identity-token/releases/new
```

### 2. Annoncer la publication

- Créer un post sur le forum n8n
- Tweeter/partager sur les réseaux sociaux
- Mettre à jour la documentation
- Notifier les utilisateurs existants

### 3. Monitorer

- Surveiller les téléchargements sur npmjs.com
- Répondre aux issues GitHub
- Vérifier les rapports de bugs
- Mettre à jour la documentation si nécessaire

---

## 🔄 Publier une Mise à Jour

### Patch (bug fix)

```bash
# 1.0.0 → 1.0.1
git checkout main
git pull
npm version patch
git push --tags
npm publish --access public
```

### Minor (nouvelle fonctionnalité)

```bash
# 1.0.0 → 1.1.0
npm version minor
git push --tags
npm publish --access public
```

### Major (breaking change)

```bash
# 1.0.0 → 2.0.0
npm version major
git push --tags
npm publish --access public
```

---

## 🗑️ Dépublication (à éviter)

⚠️ **Attention** : La dépublication peut casser les projets qui dépendent de votre package.

```bash
# Dépublier une version spécifique (possible sous 72h)
npm unpublish n8n-credentials-google-identity-token@1.0.0

# Dépublier tout le package (déconseillé)
npm unpublish n8n-credentials-google-identity-token --force
```

### Alternatives à la dépublication

1. **Deprecate** : Marquer comme obsolète sans supprimer
   ```bash
   npm deprecate n8n-credentials-google-identity-token@1.0.0 "This version has bugs, use 1.0.1 instead"
   ```

2. **Publier un patch** : Corriger les bugs et publier une nouvelle version

---

## 📚 Ressources

- [npm Publishing Guide](https://docs.npmjs.com/packages-and-modules/contributing-packages-to-the-registry)
- [Semantic Versioning](https://semver.org/)
- [n8n Community Nodes Guide](https://docs.n8n.io/integrations/community-nodes/)
- [Best Practices for npm Package Publishing](https://docs.npmjs.com/packages-and-modules/contributing-packages-to-the-registry)

---

## 🎉 Félicitations !

Une fois publié, votre package sera disponible pour toute la communauté n8n !

Les utilisateurs pourront l'installer avec :

```bash
npm install -g n8n-credentials-google-identity-token
```

Ou via l'interface n8n :

**Settings → Community Nodes → Install → `n8n-credentials-google-identity-token`**
