//
//  search.js
//  OpenParliament Server
//
//  Search across the dataset. Speeches and bills are matched with PostgreSQL
//  full-text search — stemmed, so "flooding" finds "floods" — and ranked by
//  relevance, with the matching words of each speech highlighted. Members
//  and schemes are matched by name, place and sector.
//

import { query } from '../db.js';

/** Escapes LIKE wildcards so a user's "%" or "_" is matched literally. */
function likePattern(term) {
    return `%${term.replace(/[\\%_]/g, (character) => `\\${character}`)}%`;
}

export async function search(term, limit = 20) {
    const like = likePattern(term);

    const [speeches, bills, members, schemes] = await Promise.all([
        query(`
            SELECT
                s.id,
                s.mp_id AS "mpID",
                s.bill_id AS "billID",
                s.topic,
                to_char(s.spoken_on, 'YYYY-MM-DD') AS date,
                s.duration_minutes AS "durationMinutes",
                s.excerpt,
                ts_headline('english', s.excerpt, q,
                    'StartSel=«, StopSel=», MaxWords=30, MinWords=10') AS highlight,
                ts_rank(s.search_document, q)::float8 AS rank
            FROM speeches s, websearch_to_tsquery('english', $1) q
            WHERE s.search_document @@ q
            ORDER BY rank DESC, s.spoken_on DESC
            LIMIT $2
        `, [term, limit]),
        query(`
            SELECT
                b.id,
                b.title,
                b.bill_number AS "billNumber",
                b.stage,
                ts_rank(b.search_document, q)::float8 AS rank
            FROM bills b, websearch_to_tsquery('english', $1) q
            WHERE b.search_document @@ q
            ORDER BY rank DESC, b.title
            LIMIT $2
        `, [term, limit]),
        query(`
            SELECT m.id, m.name, m.constituency, m.state, m.house, m.party_abbreviation AS "partyAbbreviation"
            FROM mps m
            WHERE m.name ILIKE $1 OR m.constituency ILIKE $1 OR m.state ILIKE $1
            ORDER BY m.name
            LIMIT $2
        `, [like, limit]),
        query(`
            SELECT s.id, s.name, s.sector
            FROM schemes s
            WHERE s.name ILIKE $1 OR s.sector ILIKE $1 OR s.summary ILIKE $1
            ORDER BY s.name
            LIMIT $2
        `, [like, limit]),
    ]);

    return { query: term, mps: members, bills, schemes, speeches };
}
