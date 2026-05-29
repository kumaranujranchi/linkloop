import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const listByUser = query({
  args: { userId: v.id("users") },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("websites")
      .withIndex("by_user", (q) => q.eq("userId", args.userId))
      .collect();
  },
});

export const listMarketplace = query({
  args: {
    niche: v.optional(v.string()),
    minDr: v.optional(v.number()),
    language: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    let q = ctx.db.query("websites").withIndex("by_verification", (q) => q.eq("isVerified", true));

    let results = await q.collect();

    // In-memory filters for dynamic criteria
    if (args.niche && args.niche !== "All") {
      results = results.filter((s) => s.niche.toLowerCase() === args.niche!.toLowerCase());
    }
    if (args.minDr) {
      results = results.filter((s) => s.dr >= args.minDr!);
    }
    if (args.language) {
      results = results.filter((s) => s.language.toLowerCase() === args.language!.toLowerCase());
    }

    return results;
  },
});

export const create = mutation({
  args: {
    userId: v.id("users"),
    url: v.string(),
    niche: v.string(),
    language: v.string(),
    country: v.string(),
    verificationType: v.string(), // "dns" | "meta" | "html"
  },
  handler: async (ctx, args) => {
    // Generate verification token
    const token = "linkloop-site-verification=" + Math.random().toString(36).substring(2, 10) + Math.random().toString(36).substring(2, 10);
    
    // Assign mock metrics to start (PRD strategy says DA/Spam is loaded once on addition)
    const mockDr = Math.floor(Math.random() * 50) + 30; // DR: 30 - 80
    const mockDa = mockDr - Math.floor(Math.random() * 8); // DA slightly lower
    const mockTraffic = (Math.floor(Math.random() * 200) + 10) + "k"; // Traffic: 10k - 210k

    return await ctx.db.insert("websites", {
      userId: args.userId,
      url: args.url,
      niche: args.niche,
      dr: mockDr,
      da: mockDa,
      traffic: mockTraffic,
      language: args.language,
      country: args.country,
      verificationType: args.verificationType,
      verificationToken: token,
      isVerified: false,
      metricsUpdatedAt: Date.now(),
      lastCheckedAt: Date.now(),
    });
  },
});

export const getById = query({
  args: { id: v.id("websites") },
  handler: async (ctx, args) => {
    return await ctx.db.get(args.id);
  },
});

export const verify = mutation({
  args: {
    id: v.id("websites"),
  },
  handler: async (ctx, args) => {
    const site = await ctx.db.get(args.id);
    if (!site) throw new Error("Property not found");

    // Simulate standard verification success
    await ctx.db.patch(args.id, {
      isVerified: true,
      lastCheckedAt: Date.now(),
    });

    return { success: true };
  },
});

export const markAsVerified = mutation({
  args: { id: v.id("websites") },
  handler: async (ctx, args) => {
    await ctx.db.patch(args.id, {
      isVerified: true,
      lastCheckedAt: Date.now(),
    });
    return { success: true };
  },
});
