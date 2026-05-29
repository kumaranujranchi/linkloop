import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listByRequest = query({
  args: { requestId: v.id("exchange_requests") },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("messages")
      .withIndex("by_request", (q) => q.eq("requestId", args.requestId))
      .order("asc")
      .collect();
  },
});

export const send = mutation({
  args: {
    requestId: v.id("exchange_requests"),
    senderId: v.string(), // "sender" | "receiver"
    body: v.string(),
    linkPreview: v.optional(
      v.object({
        domain: v.string(),
        niche: v.string(),
        dr: v.number(),
        traffic: v.string(),
        isRelevance: v.boolean(),
      })
    ),
  },
  handler: async (ctx, args) => {
    const messageId = await ctx.db.insert("messages", {
      requestId: args.requestId,
      senderId: args.senderId,
      body: args.body,
      linkPreview: args.linkPreview,
      timestamp: Date.now(),
    });

    return messageId;
  },
});
