import {
	ICredentialTestRequest,
	ICredentialType,
	INodeProperties,
} from 'n8n-workflow';

export class GoogleCloudIdentityToken implements ICredentialType {
	name = 'googleCloudIdentityTokenApi';
	displayName = 'Google Cloud Identity Token';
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
	];

	async authenticate(
		credentials: any,
		requestOptions: any,
	): Promise<any> {
		const serviceAccountJson = JSON.parse(credentials.serviceAccountJson);
		const targetAudience = credentials.targetAudience;

		// Obtenir l'identity token
		const identityToken = await this.getIdentityToken(serviceAccountJson, targetAudience);

		// Ajouter le token dans l'en-tête Authorization
		requestOptions.headers = requestOptions.headers || {};
		requestOptions.headers['Authorization'] = `Bearer ${identityToken}`;

		return requestOptions;
	}

	private async getIdentityToken(serviceAccount: any, targetAudience: string): Promise<string> {
		const { sign } = await import('jsonwebtoken');
		const { default: axios } = await import('axios');

		const now = Math.floor(Date.now() / 1000);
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

		return tokenResponse.data.id_token;
	}

	test: ICredentialTestRequest = {
		request: {
			baseURL: 'https://oauth2.googleapis.com',
			url: '/tokeninfo',
			method: 'GET',
		},
	};
}
