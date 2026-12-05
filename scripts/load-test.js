import http from "k6/http";
import { check, sleep } from "k6";

// BuildProcessDemo - Automated Performance Test
// Tests the Terraform-deployed Java application.

export const options = {
    stages: [
        { duration: "5s", target: 5 },
        { duration: "15s", target: 20 },
        { duration: "5s", target: 0 }
    ],

    thresholds: {
        // Fewer than 1% of HTTP requests should fail.
        http_req_failed: ["rate<0.01"],

        // 95% of requests should complete in under 500ms.
        http_req_duration: ["p(95)<500"],

        // At least 99% of response checks should pass.
        checks: ["rate>0.99"]
    }
};

const baseUrl = __ENV.TARGET_URL ||
    "http://127.0.0.1:8095";

export default function () {

    // Request the greeting endpoint.
    const response = http.get(
        `${baseUrl}/greet?name=DevOps`
    );

    // Verify the HTTP status and response content.
    check(response, {
        "HTTP status is 200": (r) => r.status === 200,

        "Greeting contains DevOps": (r) =>
            r.body.includes("DevOps")
    });

    // Brief pause between simulated user requests.
    sleep(0.3);
}
