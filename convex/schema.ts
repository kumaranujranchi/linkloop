import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  users: defineTable({
    name: v.string(),
    email: v.string(),
    subscriptionTier: v.string(), // "free" | "pro" | "agency"
    successfulExchanges: v.number(),
    reputationScore: v.number(), // 0 - 100
  })
    .index("by_email", ["email"]),

  websites: defineTable({
    userId: v.id("users"),
    url: v.string(),
    niche: v.string(),
    dr: v.number(),
    da: v.number(),
    traffic: v.string(), // e.g. "120k"
    language: v.string(),
    country: v.string(),
    verificationType: v.string(), // "dns" | "meta" | "html"
    verificationToken: v.string(),
    isVerified: v.boolean(),
    metricsUpdatedAt: v.number(),
    lastCheckedAt: v.number(),
  })
    .index("by_user", ["userId"])
    .index("by_niche", ["niche"])
    .index("by_verification", ["isVerified"])
    .searchIndex("search_url_niche", {
      searchField: "url",
      filterFields: ["niche"],
    }),

  exchange_requests: defineTable({
    senderSiteId: v.id("websites"),
    receiverSiteId: v.id("websites"),
    status: v.string(), // "pending" | "accepted" | "rejected" | "verified"
    proposalText: v.string(),
    createdAt: v.number(),
  })
    .index("by_sender", ["senderSiteId"])
    .index("by_receiver", ["receiverSiteId"])
    .index("by_status", ["status"]),

  messages: defineTable({
    requestId: v.id("exchange_requests"),
    senderId: v.string(), // "sender" | "receiver" (identifies party)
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
    timestamp: v.number(),
  })
    .index("by_request", ["requestId", "timestamp"]),
});
