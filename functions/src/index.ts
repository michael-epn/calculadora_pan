import { v2 as cloudinary } from 'cloudinary';
import { getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { defineSecret } from 'firebase-functions/params';
import { logger } from 'firebase-functions';
import { HttpsError, onCall, type CallableRequest } from 'firebase-functions/v2/https';

if (getApps().length === 0) {
  initializeApp();
}

const cloudName = defineSecret('CLOUDINARY_CLOUD_NAME');
const cloudApiKey = defineSecret('CLOUDINARY_API_KEY');
const cloudApiSecret = defineSecret('CLOUDINARY_API_SECRET');
const cloudinarySecrets = [cloudName, cloudApiKey, cloudApiSecret];
const cloudinaryFolder = 'panaderia_app';
const recentAuthenticationSeconds = 5 * 60;
const cloudinaryDeletionPageSize = 500;

function requireUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Debes iniciar sesión.');
  }
  if (!/^[A-Za-z0-9_-]+$/.test(uid)) {
    throw new HttpsError('permission-denied', 'El UID no es válido.');
  }
  return uid;
}

function requireRecentAuthentication(request: CallableRequest<unknown>): void {
  const authTime = request.auth?.token.auth_time;
  const now = Math.floor(Date.now() / 1000);
  if (
    typeof authTime !== 'number' ||
    now - authTime > recentAuthenticationSeconds ||
    authTime > now + 60
  ) {
    throw new HttpsError(
      'failed-precondition',
      'Vuelve a autenticarte antes de eliminar la cuenta.',
    );
  }
}

function configureCloudinary(): void {
  const name = cloudName.value();
  const key = cloudApiKey.value();
  const secret = cloudApiSecret.value();
  if (!name || !key || !secret) {
    throw new HttpsError(
      'failed-precondition',
      'Las credenciales de Cloudinary no están configuradas en el servidor.',
    );
  }
  cloudinary.config({
    cloud_name: name,
    api_key: key,
    api_secret: secret,
    secure: true,
  });
}

function validatePublicIds(value: unknown, uid: string): string[] {
  if (
    !Array.isArray(value) ||
    value.length > 100 ||
    !value.every((publicId): publicId is string => typeof publicId === 'string')
  ) {
    throw new HttpsError(
      'invalid-argument',
      'publicIds debe ser una lista de hasta 100 identificadores.',
    );
  }
  const ownedPrefix = `${cloudinaryFolder}/${uid}/`;
  const publicIds = [...new Set(value)];
  for (const publicId of publicIds) {
    if (!publicId.startsWith(ownedPrefix) || publicId.includes('\\')) {
      throw new HttpsError(
        'permission-denied',
        'Uno o más identificadores no pertenecen a tu cuenta.',
      );
    }
    const segments = publicId.slice(ownedPrefix.length).split('/');
    if (
      segments.length === 0 ||
      segments.some(
        (segment) =>
          segment.length === 0 ||
          segment === '.' ||
          segment === '..' ||
          !/^[A-Za-z0-9_.-]+$/.test(segment),
      )
    ) {
      throw new HttpsError(
        'invalid-argument',
        'Uno o más identificadores tienen un formato inválido.',
      );
    }
  }
  return publicIds;
}

async function deleteCloudinaryFolderImages(prefix: string): Promise<void> {
  const seenCursors = new Set<string>();
  let nextCursor: string | undefined;
  do {
    const response: unknown = await cloudinary.api.delete_resources_by_prefix(
      prefix,
      {
        invalidate: true,
        resource_type: 'image',
        type: 'upload',
        max_results: cloudinaryDeletionPageSize,
        ...(nextCursor ? { next_cursor: nextCursor } : {}),
      },
    );
    const cursor =
      typeof response === 'object' &&
      response !== null &&
      'next_cursor' in response &&
      typeof response.next_cursor === 'string'
        ? response.next_cursor
        : undefined;
    if (cursor && seenCursors.has(cursor)) {
      throw new Error('Cloudinary returned a repeated deletion cursor.');
    }
    if (cursor) seenCursors.add(cursor);
    nextCursor = cursor;
  } while (nextCursor);
}

export const deleteCloudinaryImages = onCall(
  {
    secrets: cloudinarySecrets,
    timeoutSeconds: 120,
  },
  async (request) => {
    const uid = requireUid(request);
    const data =
      typeof request.data === 'object' && request.data !== null
        ? (request.data as { publicIds?: unknown })
        : {};
    const publicIds = validatePublicIds(data.publicIds, uid);
    if (publicIds.length === 0) return { deleted: 0 };

    configureCloudinary();
    try {
      const results = await Promise.all(
        publicIds.map((publicId) =>
          cloudinary.uploader.destroy(publicId, {
            invalidate: true,
            resource_type: 'image',
            type: 'upload',
          }),
        ),
      );
      return {
        deleted: results.filter((result) => result.result === 'ok').length,
        results: results.map((result) => result.result),
      };
    } catch (error) {
      logger.error('Failed to delete owned Cloudinary images', {
        uid,
        publicIds,
        error,
      });
      throw new HttpsError(
        'internal',
        'No se pudieron eliminar las imágenes solicitadas.',
      );
    }
  },
);

export const onUserDeletedCascade = onCall(
  {
    secrets: cloudinarySecrets,
    timeoutSeconds: 540,
    memory: '512MiB',
  },
  async (request) => {
    const uid = requireUid(request);
    requireRecentAuthentication(request);
    configureCloudinary();

    const folderPath = `${cloudinaryFolder}/${uid}`;
    try {
      await deleteCloudinaryFolderImages(`${folderPath}/`);
      try {
        await cloudinary.api.delete_folder(folderPath);
      } catch (error) {
        const cloudinaryError = error as Error & {
          http_code?: number;
          statusCode?: number;
        };
        if (
          cloudinaryError.http_code !== 404 &&
          cloudinaryError.statusCode !== 404
        ) {
          throw error;
        }
      }

      const userDocument = getFirestore().collection('users').doc(uid);
      await getFirestore().recursiveDelete(userDocument);
      logger.info('Deleted user-owned Firestore and Cloudinary data', { uid });
      return { success: true };
    } catch (error) {
      logger.error('Failed to delete all user-owned data', { uid, error });
      throw new HttpsError(
        'internal',
        'No se pudieron eliminar todos los datos de la cuenta.',
      );
    }
  },
);
