from unittest import TestCase
from unittest.mock import AsyncMock, patch
import os
import httpx
from fastapi.testclient import TestClient
from backend.main import app


class Contract(TestCase):
    client = TestClient(app)
    body = dict(id="artwork_02", question="Renkler?", language="tr")

    @patch.dict(os.environ, ANTHROPIC_API_KEY="", ANTHROPIC_MODEL="")
    def test_missing(self):
        self.assertEqual(self.client.post('/ask', json=self.body).status_code, 503)
        self.assertEqual(self.client.post('/ask', json=dict(self.body, id='x')).status_code, 404)
        self.assertEqual(self.client.post('/ask', json=dict(self.body, language='x')).status_code, 422)

    @patch.dict(os.environ, ANTHROPIC_API_KEY="dummy", ANTHROPIC_MODEL="test")
    @patch("httpx.AsyncClient.post", new_callable=AsyncMock)
    def test_mock(self, post):
        post.return_value = httpx.Response(200, request=httpx.Request("POST", "https://example.org"),
            json={"content":[{"type":"text","text":"Sarı."}]})
        self.assertEqual(self.client.post('/ask', json=self.body).json(), {"answer":"Sarı."})
        self.assertIn("Arleslı Kadın", post.call_args.kwargs["json"]["system"])
        post.side_effect = httpx.ReadTimeout("mock")
        self.assertEqual(self.client.post('/ask', json=self.body).status_code, 502)
