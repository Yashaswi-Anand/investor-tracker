"""Unit tests for sources/company.py — the company-detail parsing.

These guard the two things that actually went wrong while writing it: an
unresolved "$26" reference being stored as though it were the company
description, and a declared chunk length being counted in characters when the
source declares it in bytes (which truncates every page containing a rupee
sign).
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sources import company  # noqa: E402


# --------------------------------------------------------------------------
# Flight-chunk resolution
# --------------------------------------------------------------------------
def _flight(records):
    """Build a flight stream the way the source page writes one."""
    return "\n".join(f"{key}:{value}" for key, value in records)


def test_resolve_follows_a_reference_to_its_text():
    body = "Incorporated in December 1978, Hy-Tech Engineers Limited is an engineer."
    flight = _flight([("26", f"T{len(body.encode()):x},{body}"), ("27", "T4,tail")])
    assert company.resolve("$26", flight, company.chunk_index(flight)) == body


def test_resolve_measures_the_declared_length_in_bytes():
    # The rupee sign is three bytes and one character. Counting characters
    # overruns the record and swallows the start of the next one.
    body = "Revenue of ₹193.44 crore in FY26."
    assert len(body.encode()) != len(body)
    flight = _flight([("26", f"T{len(body.encode()):x},{body}"), ("27", "T5,NEXT!")])
    assert company.resolve("$26", flight, company.chunk_index(flight)) == body


def test_resolve_returns_none_when_the_reference_is_absent():
    # Some references are loaded lazily and never appear in the server
    # response. Returning the literal "$26" would print it on the page as
    # though it were the company description.
    flight = _flight([("27", "T4,tail")])
    assert company.resolve("$26", flight, company.chunk_index(flight)) is None


def test_resolve_passes_plain_values_straight_through():
    flight = _flight([("26", "T4,tail")])
    offsets = company.chunk_index(flight)
    assert company.resolve("Pharmaceuticals", flight, offsets) == "Pharmaceuticals"
    assert company.resolve(None, flight, offsets) is None


def test_chunk_index_ignores_ids_that_are_not_at_a_record_boundary():
    # "12:30" inside a body is a time, not a record header.
    flight = "26:T15,open at 12:30 pm\n27:T4,tail"
    assert set(company.chunk_index(flight)) == {"26", "27"}


# --------------------------------------------------------------------------
# Trimming
# --------------------------------------------------------------------------
def test_trim_leaves_short_text_alone():
    assert company.trim("A short description.", 2000) == "A short description."


def test_trim_ends_on_a_sentence_when_one_is_near_the_limit():
    text = "First sentence here. " + "x" * 60 + ". Second sentence follows."
    trimmed = company.trim(text, 85)
    assert trimmed.endswith(".")
    assert "…" not in trimmed


def test_trim_never_cuts_mid_word():
    # The bug this exists for: a hard slice produced "including DIN-me".
    text = "Incorporated in December 1978, the company supplies hydraulic fittings"
    trimmed = company.trim(text, 40)
    assert not text.startswith(trimmed.rstrip("…") + "x")
    assert trimmed.endswith("…")
    assert trimmed.rstrip("…").split()[-1] in text.split()


def test_trim_ignores_a_sentence_break_too_early_to_use():
    # A full stop in the first quarter would throw away most of the text.
    text = "Ltd. " + "word " * 200
    trimmed = company.trim(text, 100)
    assert len(trimmed) > 50


# --------------------------------------------------------------------------
# Financials
# --------------------------------------------------------------------------
FINANCIALS_HTML = """
  <table>
    <tr><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th><th>31 Mar 2024</th></tr>
    <tr><td>Assets</td><td>175.71</td><td>170.65</td><td>146.24</td></tr>
    <tr><td>Total Income</td><td>193.44</td><td>166.71</td><td>141.17</td></tr>
    <tr><td>Profit After Tax</td><td>22.59</td><td>19.62</td><td>11.60</td></tr>
    <tr><td>Net Worth</td><td>122.02</td><td>101.25</td><td>82.22</td></tr>
    <tr><td>Something We Do Not Track</td><td>1</td><td>2</td><td>3</td></tr>
  </table>
"""


def test_parse_financials_reads_periods_and_rows():
    parsed = company.parse_financials(FINANCIALS_HTML)
    assert parsed["periods"] == ["31 Mar 2026", "31 Mar 2025", "31 Mar 2024"]
    assert parsed["rows"]["revenue"] == [193.44, 166.71, 141.17]
    assert parsed["rows"]["profit"] == [22.59, 19.62, 11.60]
    assert parsed["unit"] == "cr"
    # Rows we have no column for are dropped rather than stored under their
    # source wording, so the shape the page renders stays predictable.
    assert set(parsed["rows"]) == {"assets", "revenue", "profit", "net_worth"}


def test_parse_financials_survives_the_page_escaping_its_markup():
    escaped = FINANCIALS_HTML.replace("<", "\\u003c").replace(">", "\\u003e")
    assert company.parse_financials(escaped)["rows"]["revenue"] == [
        193.44,
        166.71,
        141.17,
    ]


def test_parse_financials_keeps_a_missing_figure_distinct_from_zero():
    html = """
      <table>
        <tr><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th></tr>
        <tr><td>Total Income</td><td>193.44</td><td>-</td></tr>
      </table>
    """
    assert company.parse_financials(html)["rows"]["revenue"] == [193.44, None]


def test_parse_financials_never_shifts_a_figure_onto_the_wrong_year():
    # A trailing footer cell must not push values off by one period.
    html = """
      <table>
        <tr><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th></tr>
        <tr><td>Total Income</td><td>193.44</td><td>166.71</td><td>audited</td></tr>
      </table>
    """
    parsed = company.parse_financials(html)
    assert len(parsed["rows"]["revenue"]) == len(parsed["periods"]) == 2
    assert parsed["rows"]["revenue"] == [193.44, 166.71]


def test_parse_financials_returns_none_when_there_is_no_table():
    assert company.parse_financials("<p>No financials published yet.</p>") is None


# --------------------------------------------------------------------------
# Strengths and risks
# --------------------------------------------------------------------------
def test_parse_highlights_reads_the_bullet_list():
    html = """
      <h2>Competitive Strengths</h2>
      <ul>
        <li>Over four decades of experience in the hydraulics industry.</li>
        <li>A portfolio of more than 11,000 SKUs.</li>
      </ul>
    """
    assert company.parse_highlights(html)["strengths"] == [
        "Over four decades of experience in the hydraulics industry.",
        "A portfolio of more than 11,000 SKUs.",
    ]


def test_parse_highlights_matches_the_sources_misspelling():
    # Some pages publish "Competitve Strengths".
    html = "<h2>Competitve Strengths</h2><ul><li>Long-standing customer base.</li></ul>"
    assert company.parse_highlights(html)["strengths"] == ["Long-standing customer base."]


def test_parse_highlights_does_not_borrow_the_next_sections_bullets():
    # A heading with no list of its own must yield nothing, not the bullets
    # belonging to whatever section follows it.
    html = """
      <h2>Competitive Strengths</h2>
      <p>Refer to the prospectus.</p>
      </ul>
      <h2>Lead Managers</h2>
      <ul><li>Some Capital Advisors Private Limited</li></ul>
    """
    assert (company.parse_highlights(html) or {}).get("strengths") is None


def test_parse_highlights_returns_none_when_nothing_is_published():
    assert company.parse_highlights("<p>Nothing here.</p>") is None


def test_parse_financials_keeps_an_interior_blank_in_place():
    # A blank cell is a year the issuer left out. Dropping it slid every later
    # figure one year older — a wrong number under a real year, silently.
    html = """
      <table>
        <tr><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th><th>31 Mar 2024</th></tr>
        <tr><td>Total Income</td><td>193.44</td><td></td><td>141.17</td></tr>
      </table>
    """
    parsed = company.parse_financials(html)
    assert parsed["rows"]["revenue"] == [193.44, None, 141.17]


def test_parse_financials_pads_a_series_shorter_than_the_periods():
    # The chart pairs periods and values by index, so a short series must be
    # padded rather than silently shifted.
    html = """
      <table>
        <tr><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th><th>31 Mar 2024</th></tr>
        <tr><td>Total Income</td><td>193.44</td><td>166.71</td></tr>
      </table>
    """
    parsed = company.parse_financials(html)
    assert parsed["rows"]["revenue"] == [193.44, 166.71, None]
    assert len(parsed["rows"]["revenue"]) == len(parsed["periods"])


def test_parse_financials_still_ignores_padding_cells_around_a_row():
    # Whitespace-only cells at the ends are layout, not data.
    html = """
      <table>
        <tr><th></th><th>Period Ended</th><th>31 Mar 2026</th><th>31 Mar 2025</th></tr>
        <tr><td></td><td>Total Income</td><td>193.44</td><td>166.71</td><td>  </td></tr>
      </table>
    """
    parsed = company.parse_financials(html)
    assert parsed["periods"] == ["31 Mar 2026", "31 Mar 2025"]
    assert parsed["rows"]["revenue"] == [193.44, 166.71]


def test_highlights_drop_the_sources_stray_backslashes():
    # The source ends each line with a literal backslash pair; it used to
    # be stored, so every bullet read "...solutions.\\".
    page = (
        '<h2>Competitive Strengths</h2><ul>'
        '<li>Comprehensive range of CNC machinery.\\\\</li>'
        '<li>More than 25 years of experience.\\\\</li></ul>'
    )
    found = company.parse_highlights(page)
    assert found["strengths"] == [
        "Comprehensive range of CNC machinery.",
        "More than 25 years of experience.",
    ]


# --------------------------------------------------------------------------
# KPIs and peer comparison
# --------------------------------------------------------------------------
_KPI_PAGE = (
    '<div class="d-card" id="kpi"><table class="kpi-table"><thead><tr><th>KPI</th>'
    "<th>Sep 30, 2026</th><th>Mar 31, 2026</th></tr></thead><tbody>"
    '<tr><td class="kpi-td-label">ROE</td><td class="kpi-td-val">12.95<!-- -->%</td>'
    '<td class="kpi-td-val">23.76<!-- -->%</td></tr>'
    '<tr><td class="kpi-td-label">Debt / Equity</td><td class="kpi-td-val">0.01<!-- -->%</td>'
    '<td class="kpi-td-val">0.02<!-- -->%</td></tr>'
    '<tr><td class="kpi-td-label">Price to Book Value</td><td class="kpi-td-val"></td>'
    '<td class="kpi-td-val">11.39</td></tr></tbody></table>'
    '<table class="kpi-table"><thead><tr><th>Metric</th><th>Pre IPO</th><th>Post IPO</th>'
    '</tr></thead><tbody><tr><td class="kpi-td-label">EPS (₹)</td><td class="kpi-td-val">-2.89</td>'
    '<td class="kpi-td-val"><span class="kpi-negative">-ve</span></td></tr>'
    '<tr><td class="kpi-td-label">P/E (x)</td><td class="kpi-td-val">45.8</td>'
    '<td class="kpi-td-val">39.94</td></tr>'
    '<tr><td class="kpi-td-label">Market Cap</td><td class="kpi-td-val" colSpan="2">'
    "₹<!-- -->24485.35<!-- --> Cr.</td></tr></tbody></table></div>"
    '<div class="d-card" id="peers"><div class="peer-grid">'
    '<div class="peer-card"><div class="peer-card-header">'
    '<div class="peer-company-name">Radico Khaitan Ltd.</div>'
    '<span class="peer-fs-link">Financial Statements - Consolidated</span></div>'
    '<div class="peer-chips"><div class="peer-chip"><span class="peer-chip-lbl">EPS Basic</span>'
    '<span class="peer-chip-val">45.16</span></div><div class="peer-chip">'
    '<span class="peer-chip-lbl">P/E (x)</span><span class="peer-chip-val">103.72</span></div>'
    '<div class="peer-chip"><span class="peer-chip-lbl">RoNW</span>'
    '<span class="peer-chip-val">18.23%</span></div></div></div>'
    '<div class="peer-card peer-card--subject"><div class="peer-card-header">'
    '<div class="peer-company-name">Carlsberg India Ltd.<span class="peer-subject-badge">'
    'Subject IPO</span></div></div><div class="peer-chips"><div class="peer-chip">'
    '<span class="peer-chip-lbl">EPS Basic</span><span class="peer-chip-val">9.28</span></div>'
    "</div></div>Compare on more parameters</div></div>"
)


def test_kpis_are_read_with_their_units():
    kpis = company.parse_kpis(_KPI_PAGE)
    assert kpis["periods"] == ["Sep 30, 2026", "Mar 31, 2026"]
    assert kpis["rows"][0] == {"key": "roe", "unit": "%", "values": [12.95, 23.76]}
    # A ratio, whatever symbol the source prints after it.
    assert kpis["rows"][1] == {"key": "debt_equity", "unit": "x", "values": [0.01, 0.02]}
    # A blank period stays blank rather than sliding the next figure over.
    assert kpis["rows"][2]["values"] == [None, 11.39]


def test_valuation_keeps_a_negative_marker_and_reads_market_cap():
    valuation = company.parse_kpis(_KPI_PAGE)["valuation"]
    assert valuation["eps"] == [-2.89, "negative"]
    assert valuation["pe"] == [45.8, 39.94]
    assert valuation["market_cap_cr"] == 24485.35


def test_peers_include_the_issuer_marked_as_subject():
    peers = company.parse_peers(_KPI_PAGE)
    assert peers[0] == {
        "name": "Radico Khaitan Ltd.",
        "subject": False,
        "basis": "Consolidated",
        "eps_basic": 45.16,
        "pe": 103.72,
        "ronw": 18.23,
    }
    assert peers[1]["name"] == "Carlsberg India Ltd."
    assert peers[1]["subject"] is True


def _peers_page(*cards):
    """cards: (name, marked by the source, EPS or None)."""
    out = '<div class="d-card" id="peers"><div class="peer-grid">'
    for name, marked, eps in cards:
        out += f'<div class="peer-card{" peer-card--subject" if marked else ""}">'
        badge = '<span class="peer-subject-badge">Subject IPO</span>' if marked else ""
        out += f'<div class="peer-company-name">{name}{badge}</div>'
        if eps is not None:
            out += (
                '<span class="peer-chip-lbl">EPS Basic</span>'
                f'<span class="peer-chip-val">{eps}</span>'
            )
        out += "</div>"
    return out + "Compare on more parameters</div></div>"


def _subjects(peers):
    return [p["name"] for p in peers if p["subject"]]


def test_the_issuer_is_found_by_name_when_the_source_marks_a_peer():
    # As published for Conceptia Technologies in December 2026.
    page = _peers_page(
        ("Conceptia Technologies Ltd.", False, 8.57),
        ("Axiscades Technologies Ltd.", False, 16.92),
        ("Asm Technologies Ltd.", True, 51.06),
    )
    peers = company.parse_peers(page, "Conceptia Technologies Limited")
    assert _subjects(peers) == ["Conceptia Technologies Ltd."]
    # Only the label moves; every figure stays with its own company.
    assert [p["eps_basic"] for p in peers] == [8.57, 16.92, 51.06]


def test_issuer_name_match_ignores_suffix_case_and_punctuation():
    page = _peers_page(("Acme &amp; Sons (India) Ltd.", False, 10), ("Other Ltd.", True, 20))
    peers = company.parse_peers(page, "ACME AND SONS INDIA PRIVATE LIMITED")
    assert _subjects(peers) == ["Acme & Sons (India) Ltd."]


def test_the_source_mark_stands_when_no_name_matches():
    # The source's own misspelling of Lalbaba Engineering.
    page = _peers_page(("Goodluck India Ltd.", False, 20), ("Lalbababa Engineering", True, 15))
    assert _subjects(company.parse_peers(page, "Lalbaba Engineering Limited")) == [
        "Lalbababa Engineering"
    ]


def test_never_more_than_one_subject():
    twice = _peers_page(("Acme Ltd.", False, 1), ("Acme Limited", True, 2), ("Other Ltd.", True, 3))
    assert _subjects(company.parse_peers(twice, "Acme Limited")) == ["Acme Limited"]
    # Two marks and no name to settle it: neither is taken on trust.
    unclear = _peers_page(("One Ltd.", True, 1), ("Two Ltd.", True, 2))
    assert _subjects(company.parse_peers(unclear, "Acme Limited")) == []


def test_an_issuer_without_figures_does_not_pass_the_label_on():
    page = _peers_page(("Acme Ltd.", False, None), ("Other Ltd.", True, 20))
    peers = company.parse_peers(page, "Acme Limited")
    assert [(p["name"], p["subject"]) for p in peers] == [("Other Ltd.", False)]


def test_a_page_without_the_sections_yields_nothing():
    assert company.parse_kpis("<html></html>") is None
    assert company.parse_peers("<html></html>") is None
