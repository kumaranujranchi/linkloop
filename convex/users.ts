import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const getById = query({
  args: { id: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.id);
  },
});

export const getByEmail = query({
  args: { email: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_email", (q) => q.eq("email", args.email))
      .first();
  },
});

export const create = mutation({
  args: {
    name: v.string(),
    email: v.string(),
    subscriptionTier: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("users")
      .withIndex("by_email", (q) => q.eq("email", args.email))
      .first();

    if (existing) {
      return existing._id;
    }

    return await ctx.db.insert("users", {
      name: args.name,
      email: args.email,
      subscriptionTier: args.subscriptionTier,
      successfulExchanges: 0,
      reputationScore: 90, // Starting default reputation
    });
  },
});

export const updateReputation = mutation({
  args: {
    id: v.id("users"),
    scoreChange: v.number(),
    exchangeChange: v.number(),
  },
  handler: async (ctx, args) => {
    const user = await ctx.db.get(args.id);
    if (!user) throw new Error("User not found");

    const newScore = Math.max(0, Math.min(100, user.reputationScore + args.scoreChange));
    await ctx.db.patch(args.id, {
      reputationScore: newScore,
      successfulExchanges: user.successfulExchanges + args.exchangeChange,
    });
  },
});
