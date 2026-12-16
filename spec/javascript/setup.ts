import "support/shims";

beforeEach(() => {
  expect.hasAssertions();

  Object.defineProperty(navigator, "serviceWorker", {
    configurable: true,
    value: { register: vi.fn<() => Promise<void>>() },
  });
});
