"""
A day on which NSE lists nothing is not an outage.

From 30 Dec 2026 NSE's two lists were empty, every run stopped at "NSE
returned no records", and issues that had just listed never got their price.
"""

import pytest

import pipeline
from sources import nse


@pytest.fixture
def lists(monkeypatch):
    """Answers for NSE's upcoming and current lists."""
    answers = {"upcoming": [], "current": []}
    monkeypatch.setattr(nse, "make_session", lambda: None)
    monkeypatch.setattr(
        nse, "_get_json",
        lambda session, url: answers["upcoming" if "upcoming" in url else "current"],
    )
    return answers


def test_empty_lists_are_an_answer(lists):
    assert nse.fetch() == ([], [])


@pytest.mark.parametrize("answer", [None, {}, {"error": "blocked"}, [{"renamed": "Acme"}]])
def test_anything_else_is_a_failure(lists, answer):
    lists["current"] = answer
    assert nse.fetch() == ([], ["current"])


class Reached(Exception):
    """The run got as far as the issues in flight."""


@pytest.fixture
def run(monkeypatch):
    logged = []

    def unfinished(slugs):
        raise Reached

    monkeypatch.setattr(pipeline.db, "fetch_unfinished", unfinished)
    monkeypatch.setattr(pipeline.db, "log_run", lambda *args: logged.append(args[1:4]))
    monkeypatch.setattr(pipeline.error_log, "report", lambda *a, **k: None)
    monkeypatch.setattr(pipeline.error_log, "report_exception", lambda *a, **k: None)
    return logged


def test_run_goes_on_to_the_issues_in_flight(lists, run):
    assert pipeline.run() == (False, "Reached: ", 0)


def test_run_stops_when_nse_did_not_answer(lists, run):
    lists["upcoming"] = lists["current"] = None
    assert pipeline.run() == (False, "NSE returned no records", 0)
    assert run == [(False, 0, "NSE returned no records")]
