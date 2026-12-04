// Shared by the tests beside it, and not one itself: the build runs only the
// .mjs files directly in tests/.

// Evaluated in the context of the view's root, so the view's ids resolve.
export async function evalOnView(app, expression) {
  const match = ((await app.findByProperty("objectName", "chatView")).matches ?? [])[0];
  if (!match) throw new Error("no chatView");
  const res = await app.inspector.send("evaluate", { objectId: match.id, expression });
  if (res.error) throw new Error(res.error);
  return res.result;
}
