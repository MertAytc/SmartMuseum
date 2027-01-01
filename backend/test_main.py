from unittest import TestCase
from unittest.mock import AsyncMock, patch
import os
import httpx
from fastapi.testclient import TestClient
from backend.main import app


@patch.dict(os.environ, MUSEUM_ACCESS_CODE="sample-test-only-code")
class Contract(TestCase):
    client = TestClient(app, headers={"Authorization":"Bearer sample-test-only-code"})
    body = dict(id="artwork_02", question="Renkler?", language="tr")

    def test_access(self):
        anonymous = TestClient(app)
        self.assertEqual(anonymous.get('/health').status_code, 200)
        self.assertEqual(anonymous.post('/ask', json=self.body).status_code, 401)
        with patch.dict(os.environ, MUSEUM_ACCESS_CODE=""):
            self.assertEqual(self.client.post('/ask', json=self.body).status_code, 503)

    def test_limit(self):
        from collections import deque
        from time import monotonic
        with patch("backend.main.requests", deque([monotonic()] * 12)):
            self.assertEqual(self.client.post('/ask', json=self.body).status_code, 429)

    @patch.dict(os.environ, ANTHROPIC_API_KEY="", ANTHROPIC_MODEL="")
    def test_missing(self):
        self.assertEqual(self.client.post('/ask', json=self.body).status_code, 503)
        self.assertEqual(self.client.post('/ask', json=dict(self.body, id='x')).status_code, 404)
        self.assertEqual(self.client.post('/ask', json=dict(self.body, language='x')).status_code, 422)

    @patch.dict(os.environ, ANTHROPIC_API_KEY="dummy", ANTHROPIC_MODEL="")
    @patch("httpx.AsyncClient.post", new_callable=AsyncMock)
    def test_mock(self, post):
        post.return_value = httpx.Response(200, request=httpx.Request("POST", "https://example.org"),
            json={"content":[{"type":"text","text":"Sarı."}]})
        self.assertEqual(self.client.post('/ask', json=self.body).json(), {"answer":"Sarı."})
        self.assertIn("Arleslı Kadın", post.call_args.kwargs["json"]["system"])
        self.assertEqual(post.call_args.kwargs["json"]["model"], "claude-haiku-5-5")
        post.side_effect = httpx.ReadTimeout("mock")
        self.assertEqual(self.client.post('/ask', json=self.body).status_code, 502)

    @patch.dict(os.environ, ANTHROPIC_API_KEY="dummy", ANTHROPIC_MODEL="test")
    @patch("httpx.AsyncClient.post", new_callable=AsyncMock)
    def test_followup_and_safe_errors(self, post):
        history = [{"role": "user", "content": "Who painted it?"},
                   {"role": "assistant", "content": "Van Gogh."}]
        for status in (400, 401, 403, 404, 429, 529):
            post.return_value = httpx.Response(
                status, request=httpx.Request("POST", "https://example.org"),
                text="private upstream diagnostic",
            )
            result = self.client.post('/ask', json=dict(
                self.body, language="en", question="Who is shown?", history=history))
            self.assertEqual(result.status_code, 502)
            self.assertNotIn("private upstream diagnostic", result.text)
            self.assertNotIn("dummy", result.text)
            payload = post.call_args.kwargs["json"]
            self.assertEqual(payload["messages"][:-1], history)
            self.assertEqual(payload["messages"][-1]["content"], "Who is shown?")
            self.assertIn("in en", payload["system"])

    @patch.dict(os.environ, ANTHROPIC_API_KEY="dummy")
    @patch("httpx.AsyncClient.post", new_callable=AsyncMock)
    def test_search(self, post):
        url = "https://www.metmuseum.org/art/collection"
        post.return_value = httpx.Response(200, request=httpx.Request("POST", "https://example.org"),
            json={"content":[{"type":"text","text":"Looking up..."},
                             {"type":"server_tool_use","name":"web_search"},
                             {"type":"web_search_tool_result","content":[]},
                             {"type":"text","text":"Sanatçı", "citations":[{"url":url}]},
                             {"type":"text","text":"Van Gogh.", "citations":[{"url":url}]}]})
        response = self.client.post('/ask', json=self.body)
        self.assertEqual(response.json()['answer'], "Sanatçı Van Gogh.\n\nKaynaklar\n" + url)
        tool = post.call_args.kwargs['json']['tools'][0]
        self.assertEqual(tool['name'], 'web_search')
        self.assertEqual(tool['max_uses'], 4)

    def test_search_error_and_truncation(self):
        from backend.main import format_answer
        blocks = [{"type":"web_search_tool_result","content":{"type":"web_search_tool_result_error"}},
                  {"type":"text","text":"Not enough evidence."}]
        self.assertIn('No verifiable', format_answer({'content':blocks}, 'en'))
        result = format_answer({'stop_reason':'max_tokens','content':[
            {"type":"text","text":"Paris’te yaptı. Ayrıca küçük bir y"}]}, 'tr')
        self.assertIn('Paris’te yaptı.', result)
        self.assertNotIn('küçük', result)
