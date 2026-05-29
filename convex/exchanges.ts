import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const create = mutation({
  args: {
    senderSiteId: v.id("websites"),
    receiverSiteId: v.id("websites"),
    proposalText: v.string(),
  },
  handler: async (ctx, args) => {
    // Check if request already exists
    const existing = await ctx.db
      .query("exchange_requests")
      .withIndex("by_sender", (q) => q.eq("senderSiteId", args.senderSiteId))
      .collect();

    const duplicate = existing.find((req) => req.receiverSiteId === args.receiverSiteId);
    if (duplicate) {
      return duplicate._id;
    }

    return await ctx.db.insert("exchange_requests", {
      senderSiteId: args.senderSiteId,
      receiverSiteId: args.receiverSiteId,
      status: "pending",
      proposalText: args.proposalText,
      createdAt: Date.now(),
    });
  },
});

export const getDetails = query({
  args: { id: v.id("exchange_requests") },
  handler: async (ctx, args) => {
    const request = await ctx.db.get(args.id);
    if (!request) return null;

    const senderSite = await ctx.db.get(request.senderSiteId);
    const receiverSite = await ctx.db.get(request.receiverSiteId);

    return {
      ...request,
      senderSite,
      receiverSite,
    };
  },
});

export const listByUser = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    // 1. Fetch all user websites
    const userSites = await ctx.db
      .query("websites")
      .withIndex("by_user", (q) => q.eq("userId", args.userId))
      .collect();

    const userSiteIds = new Set(userSites.map((s) => s._id));

    // 2. Fetch requests where user site is sender or receiver
    const allRequests = await ctx.db.query("exchange_requests").collect();

    const filtered = allRequests.filter(
      (req) => userSiteIds.has(req.senderSiteId) || userSiteIds.has(req.receiverSiteId)
    );

    // 3. Populate site details
    const populated = [];
    for (const req of filtered) {
      const senderSite = await ctx.db.get(req.senderSiteId);
      const receiverSite = await ctx.db.get(req.receiverSiteId);
      populated.push({
        ...req,
        senderSite,
        receiverSite,
      });
    }

    return populated;
  },
});

export const updateStatus = mutation({
  args: {
    id: v.id("exchange_requests"),
    status: v.string(), // "accepted" | "rejected" | "verified"
  },
  handler: async (ctx, args) => {
    const req = await ctx.db.get(args.id);
    if (!req) throw new Error("Request not found");

    await ctx.db.patch(args.id, {
      status: args.status,
    });

    // If verified, update users successful exchange count
    if (args.status === "verified") {
      const senderSite = await ctx.db.get(req.senderSiteId);
      const receiverSite = await ctx.db.get(req.receiverSiteId);
      if (senderSite && receiverSite) {
        // Increment exchanges for both users
        const sender = await ctx.db.get(senderSite.userId);
        if (sender) {
          await ctx.db.patch(senderSite.userId, {
            successfulExchanges: sender.successfulExchanges + 1,
            reputationScore: Math.min(100, sender.reputationScore + 2),
          });
        }
        const receiver = await ctx.db.get(receiverSite.userId);
        if (receiver) {
          await ctx.db.patch(receiverSite.userId, {
            successfulExchanges: receiver.successfulExchanges + 1,
            reputationScore: Math.min(100, receiver.reputationScore + 2),
          });
        }
      }
    }

    return { success: true };
  },
});
