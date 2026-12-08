const { spawn } = require("child_process");
const http = require("http");
const path = require("path");

const EMULATOR_JAR = path.join(
  process.env.USERPROFILE || "C:\\Users\\User",
  ".cache",
  "firebase",
  "emulators",
  "cloud-firestore-emulator-v1.19.8.jar"
);

function waitForEmulator(port = 8080, maxRetries = 60) {
  return new Promise((resolve, reject) => {
    let retries = 0;
    const interval = setInterval(() => {
      retries++;
      const req = http.get(`http://127.0.0.1:${port}`, (res) => {
        clearInterval(interval);
        resolve();
      });
      req.on("error", () => {
        if (retries >= maxRetries) {
          clearInterval(interval);
          reject(new Error("Emulator failed to start within timeout."));
        }
      });
      req.end();
    }, 500);
  });
}

async function main() {
  const testScript = process.argv[2] || "marks_authorization_test.js";
  console.log(`Starting Firestore emulator using: ${EMULATOR_JAR}`);

  const emulator = spawn("java", [
    "-jar",
    EMULATOR_JAR,
    "--host",
    "127.0.0.1",
    "--port",
    "8080",
  ], {
    stdio: ["ignore", "pipe", "pipe"],
  });

  emulator.stdout.on("data", (d) => {
    console.log("[EMULATOR]", d.toString().trim());
  });

  emulator.stderr.on("data", (d) => {
    console.error("[EMULATOR ERR]", d.toString().trim());
  });

  try {
    await waitForEmulator(8080);
    console.log("Firestore emulator is active on 127.0.0.1:8080\n");

    const testProc = spawn("node", [testScript], {
      cwd: __dirname,
      stdio: "inherit",
    });

    testProc.on("exit", (code) => {
      emulator.kill();
      process.exit(code || 0);
    });
  } catch (err) {
    console.error("Error starting emulator:", err);
    emulator.kill();
    process.exit(1);
  }
}

main();
