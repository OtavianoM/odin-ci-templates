import http from "k6/http";
import { check, sleep } from "k6";

export const options = {
  thresholds: {
    http_req_failed: ["rate<0.01"], // menos de 1% de erro
    http_req_duration: ["p(95)<500"], // 95% das requisições abaixo de 500ms
  },
};

export default function () {
  const baseUrl = __ENV.BASE_URL;
  const healthPath = __ENV.HEALTH_PATH || "/actuator/health";
  const headers = __ENV.AUTH_TOKEN
    ? { Authorization: `Bearer ${__ENV.AUTH_TOKEN}` }
    : {};

  const res = http.get(`${baseUrl}${healthPath}`, { headers });

  check(res, {
    "status is 200": (r) => r.status === 200,
  });

  sleep(1);
}
