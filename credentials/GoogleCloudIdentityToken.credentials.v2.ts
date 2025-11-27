import {
	ICredentialTestRequest,
	ICredentialType,
	INodeProperties,
} from 'n8n-workflow';

// Cache simple pour les tokens
const tokenCache = new Map<string, { token: string; expiry: number }>();

export class GoogleCloudIdentityTokenV2 implements ICredentialType {
	name = 'googleCloudIdentityTokenApiV2';
	displayName = 'Google Cloud Identity Token (Cached)';
	documentationUrl = 'https://cloud.google.com/docs/authentication/get-id-token';

	properties: INodeProperties[] = [
		{
			displayName: 'Service Account JSON',
			name: 'serviceAccountJson',
			type: 'string',
			typeOptions: {
				password: true,
			},
			default: '',
			required: true,
			description: 'The JSON key file content of your Google Cloud service account',
		},
		{
			displayName: 'Target Audience',
			name: 'targetAudience',
			type: 'string',
			default: '',
			required: true,
			description: 'The audience (aud claim) for the identity token - typically the URL of the service you want to call',
			placeholder: 'https://your-service.run.app',
		},
		{
			displayName: 'Enable Token Cache',
			name: 'enableCache',
			type: 'boolean',
			default: true,
			description: 'Whether to cache the token to reduce API calls. Tokens are cached for 50 minutes.',
		},
	];

	async authenticate(
		credentials: any,
		requestOptions: any,
	): Promise<any> {
		const serviceAccountJson = JSON.parse(credentials.serviceAccountJson);
		const targetAudience = credentials.targetAudience;
		const useCache = credentials.enableCache !== false; // Default to true

		// Obtenir l'identity token (avec cache si activé)
		const identityToken = await this.getIdentityToken(serviceAccountJson, targetAudience, useCache);

		// Ajouter le token dans l'en-tête Authorization
		requestOptions.headers = requestOptions.headers || {};
		requestOptions.headers['Authorization'] = `Bearer ${identityToken}`;

		return requestOptions;
	}

	private async getIdentityToken(serviceAccount: any, targetAudience: string, useCache: boolean = true): Promise<string> {
		const cacheKey = `${serviceAccount.client_email}:${targetAudience}`;
		const now = Math.floor(Date.now() / 1000);

		// Vérifier le cache si activé
		if (useCache && tokenCache.has(cacheKey)) {
			const cached = tokenCache.get(cacheKey)!;
			// Vérifier si le token est encore valide (avec 5 min de marge de sécurité)
			if (cached.expiry > now + 300) {
				return cached.token;
			}
			// Token expiré, le supprimer du cache
			tokenCache.delete(cacheKey);
		}

		// Générer un nouveau token
		const { sign } = await import('jsonwebtoken');
		const { default: axios } = await import('axios');

		const expiry = now + 3600; // 1 heure

		// Créer le JWT pour demander un identity token
		const payload = {
			iss: serviceAccount.client_email,
			sub: serviceAccount.client_email,
			aud: 'https://oauth2.googleapis.com/token',
			iat: now,
			exp: expiry,
			target_audience: targetAudience,
		};

		// Signer le JWT avec la clé privée du service account
		const privateKey = serviceAccount.private_key;
		const assertion = sign(payload, privateKey, { algorithm: 'RS256' });

		// Échanger le JWT contre un identity token
		const tokenResponse = await axios.post(
			'https://oauth2.googleapis.com/token',
			new URLSearchParams({
				grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
				assertion: assertion,
			}),
			{
				headers: {
					'Content-Type': 'application/x-www-form-urlencoded',
				},
			},
		);

		const identityToken = tokenResponse.data.id_token;

		// Mettre en cache si activé (cache pendant 50 minutes pour être sûr)
		if (useCache) {
			tokenCache.set(cacheKey, {
				token: identityToken,
				expiry: now + 3000, // 50 minutes
			});
		}

		return identityToken;
	}

	test: ICredentialTestRequest = {
		request: {
			baseURL: 'https://oauth2.googleapis.com',
			url: '/tokeninfo',
			method: 'GET',
		},
	};
}
