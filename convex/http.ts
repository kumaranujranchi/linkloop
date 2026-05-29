import { httpRouter } from "convex/server";
import { httpAction } from "./_generated/server";
import { api } from "./_generated/api";

const http = httpRouter();

// Helper to create JSON responses with standard headers
function jsonResponse(data: any, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
    },
  });
}

// Handle OPTIONS preflight requests
const handleOptions = httpAction(async (ctx, request) => {
  return new Response(null, {
    status: 204,
    headers: {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
    },
  });
});

// Users
http.route({
  path: "/api/users/create",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const userId = await ctx.runMutation(api.users.create, {
      name: body.name,
      email: body.email,
      subscriptionTier: body.subscriptionTier || "free",
    });
    const user = await ctx.runQuery(api.users.getById, { id: userId });
    return jsonResponse(user);
  }),
});

http.route({
  path: "/api/users/get",
  method: "GET",
  handler: httpAction(async (ctx, request) => {
    const url = new URL(request.url);
    const email = url.searchParams.get("email");
    if (email) {
      const user = await ctx.runQuery(api.users.getByEmail, { email });
      return jsonResponse(user);
    }
    const id = url.searchParams.get("id") as any;
    if (id) {
      const user = await ctx.runQuery(api.users.getById, { id });
      return jsonResponse(user);
    }
    return jsonResponse({ error: "Missing email or id parameter" }, 400);
  }),
});

// Websites
http.route({
  path: "/api/websites/list",
  method: "GET",
  handler: httpAction(async (ctx, request) => {
    const url = new URL(request.url);
    const userId = url.searchParams.get("userId") as any;
    if (!userId) return jsonResponse({ error: "Missing userId" }, 400);

    const websites = await ctx.runQuery(api.websites.listByUser, { userId });
    return jsonResponse(websites);
  }),
});

http.route({
  path: "/api/websites/create",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const siteId = await ctx.runMutation(api.websites.create, {
      userId: body.userId,
      url: body.url,
      niche: body.niche,
      language: body.language,
      country: body.country,
      verificationType: body.verificationType,
    });
    return jsonResponse({ id: siteId });
  }),
});

http.route({
  path: "/api/websites/verify",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const result = await ctx.runAction(api.verification.verifyDomainAction, { id: body.id });
    return jsonResponse(result);
  }),
});

// Marketplace (Discovery)
http.route({
  path: "/api/marketplace",
  method: "GET",
  handler: httpAction(async (ctx, request) => {
    const url = new URL(request.url);
    const niche = url.searchParams.get("niche") || undefined;
    const minDr = url.searchParams.get("minDr") ? parseInt(url.searchParams.get("minDr")!) : undefined;
    const language = url.searchParams.get("language") || undefined;

    const websites = await ctx.runQuery(api.websites.listMarketplace, { niche, minDr, language });
    return jsonResponse(websites);
  }),
});

// Exchange Requests
http.route({
  path: "/api/exchanges/create",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const requestId = await ctx.runMutation(api.exchanges.create, {
      senderSiteId: body.senderSiteId,
      receiverSiteId: body.receiverSiteId,
      proposalText: body.proposalText,
    });
    return jsonResponse({ id: requestId });
  }),
});

http.route({
  path: "/api/exchanges/list",
  method: "GET",
  handler: httpAction(async (ctx, request) => {
    const url = new URL(request.url);
    const userId = url.searchParams.get("userId") as any;
    if (!userId) return jsonResponse({ error: "Missing userId" }, 400);

    const exchanges = await ctx.runQuery(api.exchanges.listByUser, { userId });
    return jsonResponse(exchanges);
  }),
});

http.route({
  path: "/api/exchanges/updateStatus",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const result = await ctx.runMutation(api.exchanges.updateStatus, {
      id: body.id,
      status: body.status,
    });
    return jsonResponse(result);
  }),
});

http.route({
  path: "/api/exchanges/verifyLink",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const result = await ctx.runAction(api.exchanges_actions.verifyLinkPlacementAction, {
      id: body.id,
    });
    return jsonResponse(result);
  }),
});

// Messages
http.route({
  path: "/api/messages/list",
  method: "GET",
  handler: httpAction(async (ctx, request) => {
    const url = new URL(request.url);
    const requestId = url.searchParams.get("requestId") as any;
    if (!requestId) return jsonResponse({ error: "Missing requestId" }, 400);

    const messages = await ctx.runQuery(api.chats.listByRequest, { requestId });
    return jsonResponse(messages);
  }),
});

http.route({
  path: "/api/messages/send",
  method: "POST",
  handler: httpAction(async (ctx, request) => {
    const body = await request.json();
    const messageId = await ctx.runMutation(api.chats.send, {
      requestId: body.requestId,
      senderId: body.senderId,
      body: body.body,
      linkPreview: body.linkPreview,
    });
    return jsonResponse({ id: messageId });
  }),
});

// Route CORS preflights
http.route({ path: "/api/users/create", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/users/get", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/websites/list", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/websites/create", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/websites/verify", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/marketplace", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/exchanges/create", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/exchanges/list", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/exchanges/updateStatus", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/exchanges/verifyLink", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/messages/list", method: "OPTIONS", handler: handleOptions });
http.route({ path: "/api/messages/send", method: "OPTIONS", handler: handleOptions });

export default http;
