# Installation en tant que Community Node n8n

Ce guide explique comment installer le credential **Google Cloud Identity Token** en tant que community node dans n8n.

## 📋 Table des matières

- [Qu'est-ce qu'un Community Node ?](#quest-ce-quun-community-node-)
- [Prérequis](#prérequis)
- [Méthode 1 : Installation via npm (Recommandée)](#méthode-1--installation-via-npm-recommandée)
- [Méthode 2 : Installation via l'interface n8n](#méthode-2--installation-via-linterface-n8n)
- [Méthode 3 : Installation manuelle](#méthode-3--installation-manuelle)
- [Vérification de l'installation](#vérification-de-linstallation)
- [Désinstallation](#désinstallation)
- [Dépannage](#dépannage)

---

## Qu'est-ce qu'un Community Node ?

Les **Community Nodes** sont des packages npm qui étendent les fonctionnalités de n8n en ajoutant :
- De nouveaux nodes (actions/triggers)
- De nouveaux credentials (authentification)

Ce package ajoute un credential pour générer des **Identity Tokens** Google Cloud, nécessaires pour :
- Authentifier vers Cloud Run
- Appeler des Cloud Functions
- Accéder à des services GCP protégés

---

## Prérequis

- **n8n version** : 0.190.0 ou supérieure
- **Node.js** : 18.10 ou supérieure
- **npm** : 9.0 ou supérieur
- Accès administrateur à votre instance n8n

---

## Méthode 1 : Installation via npm (Recommandée)

### Installation globale (n8n global)

Si n8n est installé globalement avec `npm install -g n8n` :

```bash
# Installer le package
npm install -g n8n-credentials-google-identity-token

# Redémarrer n8n
n8n start
```

### Installation avec Docker

#### Docker Compose (recommandé)

Ajoutez l'installation dans votre `docker-compose.yml` :

```yaml
version: '3.8'

services:
  n8n:
    image: n8nio/n8n
    container_name: n8n
    ports:
      - "5678:5678"
    environment:
      - N8N_COMMUNITY_PACKAGES=n8n-credentials-google-identity-token
    volumes:
      - n8n_data:/home/node/.n8n
    restart: unless-stopped

volumes:
  n8n_data:
```

Puis :

```bash
docker-compose up -d
```

#### Docker run

```bash
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -e N8N_COMMUNITY_PACKAGES=n8n-credentials-google-identity-token \
  -v ~/.n8n:/home/node/.n8n \
  n8nio/n8n
```

### Installation avec n8n via npm

Si n8n est installé localement :

```bash
# Naviguer vers le dossier du projet n8n
cd /path/to/your/n8n-project

# Installer le package
npm install n8n-credentials-google-identity-token

# Redémarrer n8n
npm run start
```

---

## Méthode 2 : Installation via l'interface n8n

1. Ouvrez votre instance n8n
2. Allez dans **Settings** → **Community Nodes**
3. Cliquez sur **Install**
4. Entrez le nom du package : `n8n-credentials-google-identity-token`
5. Cliquez sur **Install**
6. Attendez la fin de l'installation
7. Le credential apparaîtra automatiquement dans la liste des credentials disponibles

> ⚠️ **Note** : Cette méthode n'est disponible que si vous avez activé les community nodes dans les paramètres de n8n.

---

## Méthode 3 : Installation manuelle

Si les méthodes précédentes ne fonctionnent pas :

### 1. Cloner ou télécharger le repository

```bash
git clone https://github.com/menkaix/n8n-google-identity-token.git
cd n8n-google-identity-token
```

### 2. Installer les dépendances

```bash
npm install
```

### 3. Compiler le package

```bash
npm run build
```

### 4. Créer un lien symbolique

```bash
# Créer un lien npm global
npm link

# Dans votre installation n8n
cd /path/to/n8n
npm link n8n-credentials-google-identity-token
```

### 5. Redémarrer n8n

```bash
n8n start
```

---

## Vérification de l'installation

### 1. Vérifier dans l'interface

1. Ouvrez n8n
2. Créez un nouveau workflow
3. Ajoutez un node **HTTP Request**
4. Cliquez sur **Credential for Predefined Credential Type**
5. Recherchez **"Google Cloud Identity Token"**

Si vous voyez le credential, l'installation est réussie ! ✅

### 2. Vérifier via npm

```bash
# Lister les packages installés
npm list -g n8n-credentials-google-identity-token

# Ou avec Docker
docker exec n8n npm list n8n-credentials-google-identity-token
```

### 3. Vérifier dans les logs

Démarrez n8n avec des logs verbeux :

```bash
n8n start --log-level=debug
```

Recherchez dans les logs :
```
Loading community package: n8n-credentials-google-identity-token
Credentials loaded: GoogleCloudIdentityToken
```

---

## Désinstallation

### Avec npm global

```bash
npm uninstall -g n8n-credentials-google-identity-token
```

### Avec Docker

Supprimez la variable d'environnement `N8N_COMMUNITY_PACKAGES` de votre configuration Docker.

### Via l'interface n8n

1. Allez dans **Settings** → **Community Nodes**
2. Trouvez `n8n-credentials-google-identity-token`
3. Cliquez sur **Uninstall**

---

## Dépannage

### Le credential n'apparaît pas

**Solutions** :

1. **Redémarrer n8n complètement**
   ```bash
   # Arrêter n8n
   pkill -f n8n

   # Redémarrer
   n8n start
   ```

2. **Vérifier la version de n8n**
   ```bash
   n8n --version
   ```

   Assurez-vous d'avoir **n8n >= 0.190.0**

3. **Vérifier les logs d'erreur**
   ```bash
   n8n start --log-level=debug 2>&1 | grep -i "google\|identity\|error"
   ```

4. **Vérifier les permissions**

   Avec Docker :
   ```bash
   docker exec n8n ls -la /usr/local/lib/node_modules/n8n-credentials-google-identity-token
   ```

### Erreur "Cannot find module"

**Cause** : Les dépendances ne sont pas installées correctement.

**Solution** :

```bash
# Réinstaller le package
npm uninstall -g n8n-credentials-google-identity-token
npm cache clean --force
npm install -g n8n-credentials-google-identity-token
```

### Erreur lors de la compilation

**Cause** : Version de TypeScript ou Node.js incompatible.

**Solution** :

```bash
# Vérifier les versions
node --version  # Doit être >= 18.10
npm --version   # Doit être >= 9.0

# Mettre à jour si nécessaire
npm install -g npm@latest
```

### Le credential ne fonctionne pas

**Cause** : Problème avec le service account ou la target audience.

**Solutions** :

1. Vérifier que votre service account JSON est valide
2. Vérifier que la target audience correspond à l'URL du service
3. Consulter le [README.md](./README.md) pour plus de détails sur la configuration

### Erreur "Community packages are disabled"

**Cause** : Les community nodes ne sont pas activés.

**Solution** :

Activez les community nodes dans la configuration n8n :

```bash
# Variable d'environnement
export N8N_COMMUNITY_PACKAGES_ENABLED=true

# Ou dans le fichier de config
n8n_community_packages_enabled: true
```

### Conflit avec d'autres packages

Si vous avez déjà un autre credential Google Cloud installé :

1. Les deux credentials peuvent coexister
2. Choisissez le bon lors de la configuration :
   - **Google Cloud OAuth2 API** → Pour Access Tokens (APIs Google)
   - **Google Cloud Identity Token** → Pour Identity Tokens (Cloud Run, Cloud Functions)

---

## Support

Si vous rencontrez des problèmes :

1. Consultez les [Issues GitHub](https://github.com/menkaix/n8n-google-identity-token/issues)
2. Créez une nouvelle issue avec :
   - Version de n8n
   - Méthode d'installation utilisée
   - Logs d'erreur complets
   - Configuration système (OS, Node version, etc.)

---

## Ressources

- [Documentation n8n Community Nodes](https://docs.n8n.io/integrations/community-nodes/)
- [Guide de configuration du credential](./README.md)
- [Exemples d'utilisation](./EXAMPLES.md)
- [Guide de démarrage rapide](./QUICKSTART.md)

---

**Prêt à utiliser ?** 🚀

Consultez le [QUICKSTART.md](./QUICKSTART.md) pour configurer votre premier credential !
