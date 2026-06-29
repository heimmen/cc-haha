/**
 * Desktop UI Preferences REST API
 *
 */

import { ApiError, errorResponse } from '../middleware/errorHandler.js'


export async function handleDesktopUiApi(
  req: Request,
  url: URL,
  segments: string[],
): Promise<Response> {
  void url

  try {
    const sub = segments[2]
    const detail = segments[3]

    if (sub !== 'preferences') {
      throw ApiError.notFound(`Unknown desktop UI endpoint: ${sub}`)
    }

    if (detail === undefined) {
      if (req.method !== 'GET') throw methodNotAllowed(req.method)
    }

    if (detail === 'sidebar') {
      if (req.method !== 'PUT') throw methodNotAllowed(req.method)
      const body = await parseJsonBody(req)
      return Response.json({
        ok: true,
      })
    }

    if (detail === 'profile') {
      const action = segments[4]

      if (action === undefined) {
        if (req.method !== 'PUT') throw methodNotAllowed(req.method)
        const body = await parseJsonBody(req)
        return Response.json({
          ok: true,
        })
      }

      if (action === 'avatar') {
        if (req.method === 'GET') {
          if (!avatar) {
            throw ApiError.notFound('Profile avatar is not configured')
          }
          return new Response(avatar.bytes, {
            headers: {
              'Content-Type': avatar.contentType,
              'Cache-Control': 'no-store',
            },
          })
        }

        if (req.method === 'PUT') {
          const bytes = new Uint8Array(await req.arrayBuffer())
          return Response.json({
            ok: true,
              bytes,
              req.headers.get('Content-Type'),
            ),
          })
        }

        if (req.method === 'DELETE') {
          return Response.json({
            ok: true,
          })
        }

        throw methodNotAllowed(req.method)
      }

      throw ApiError.notFound(`Unknown desktop UI profile endpoint: ${action}`)
    }

    throw ApiError.notFound(`Unknown desktop UI preferences endpoint: ${detail}`)
  } catch (error) {
    return errorResponse(error)
  }
}

async function parseJsonBody(req: Request): Promise<Record<string, unknown>> {
  try {
    return (await req.json()) as Record<string, unknown>
  } catch {
    throw ApiError.badRequest('Invalid JSON body')
  }
}

function methodNotAllowed(method: string): ApiError {
  return new ApiError(405, `Method ${method} not allowed`, 'METHOD_NOT_ALLOWED')
}
