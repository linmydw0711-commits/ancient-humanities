const BASE = '/api'

function buildQuery(params) {
  if (!params) return ''
  const search = new URLSearchParams()
  for (const [key, value] of Object.entries(params)) {
    if (value === undefined || value === null || value === '') continue
    if (Array.isArray(value)) {
      for (const item of value) search.append(key, item)
      continue
    }
    search.append(key, value)
  }
  const qs = search.toString()
  return qs ? `?${qs}` : ''
}

export async function apiGet(path, params) {
  const response = await fetch(`${BASE}${path}${buildQuery(params)}`, {
    headers: { Accept: 'application/json' },
  })
  const body = await response.json().catch(() => null)
  if (!response.ok) {
    const error = new Error(body?.error?.message || '请求失败，请稍后再试')
    error.status = response.status
    error.code = body?.error?.code
    throw error
  }
  return body
}

export const api = {
  home: () => apiGet('/home'),

  books: (params) => apiGet('/books', params),
  book: (bookId) => apiGet(`/books/${encodeURIComponent(bookId)}`),
  edition: (bookId, editionName) =>
    apiGet(`/books/${encodeURIComponent(bookId)}/editions/${encodeURIComponent(editionName)}`),
  compare: (bookId, versions) => apiGet(`/books/${encodeURIComponent(bookId)}/compare`, { v: versions }),

  persons: (params) => apiGet('/persons', params),
  person: (personId) => apiGet(`/persons/${encodeURIComponent(personId)}`),
  textualPerson: (textualPersonId) =>
    apiGet(`/textual-persons/${encodeURIComponent(textualPersonId)}`),

  events: (params) => apiGet('/events', params),
  event: (eventName) => apiGet(`/events/${encodeURIComponent(eventName)}`),
  textualEvent: (name) => apiGet(`/textual-events/${encodeURIComponent(name)}`),

  records: (params) => apiGet('/records', params),
  record: (recordId) => apiGet(`/records/${encodeURIComponent(recordId)}`),

  search: (params) => apiGet('/search', params),
  verification: (params) => apiGet('/verification', params),
  about: () => apiGet('/about'),
}