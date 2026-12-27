export default {
  extends: ["@commitlint/config-conventional"],
  // Dependabot writes its own messages, with URLs longer than the line limit.
  ignores: [(message) => /^Signed-off-by: dependabot\[bot\]/m.test(message)],
  rules: {
    "header-max-length": [2, "always", 72],
  },
};
