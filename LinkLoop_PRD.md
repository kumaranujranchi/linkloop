# LinkLoop PRD

## Product Name
LinkLoop — SEO Link Exchange Platform

## Overview
A mobile-first platform where bloggers, SEO professionals, SaaS founders, and website owners can discover, verify, and exchange backlinks.

## MVP Goals
- User authentication
- Website submission & verification
- Website discovery
- Link exchange requests
- Real-time chat
- Backlink verification
- Notifications
- Admin moderation

## Target Users
- Bloggers
- SEO Agencies
- SaaS Founders
- Affiliate Marketers
- Niche Site Owners

## Core Features

### Authentication
- Email login/signup
- Google login
- Password reset

### Website Management
- Add website
- Verify ownership via Meta Tag, DNS TXT, or HTML file
- Store DA, Spam Score, Traffic metrics

### Discovery
- Search websites
- Filter by niche, DA, country, language

### Link Exchange
- Send requests
- Accept/reject requests
- Track status

### Messaging
- Real-time chat
- Link sharing

### Backlink Verification
- Verify backlink existence
- Check dofollow/nofollow
- Track health status

### Reputation System
- Ratings
- Successful exchange count
- Spam reporting

## Smart SEO Metrics Strategy

### MVP Cost Optimization
- Fetch DA/Spam Score once when website is added
- No automatic monthly refresh
- Refresh every 90 days or on manual request
- Store:
  - metrics_updated_at
  - last_checked_at

### UI Example
- DA: 42
- Spam Score: 2%
- Metrics Updated: Jan 2026
- Last Checked: Today

## Monetization

### Free Plan
- 1 website listing
- 7-day visibility
- Limited exchange requests

### Pro Plan
- Unlimited websites
- Priority placement
- Advanced filters
- Manual metric refresh

### Agency Plan
- Team access
- Bulk outreach

## Recommended Tech Stack

### Mobile
- Flutter
- Riverpod
- Go Router

### Backend
- Supabase
- PostgreSQL
- Edge Functions

### Search
- Meilisearch

### Notifications
- Firebase Cloud Messaging

### Admin
- Next.js

## Success Metrics
- Active users
- Website submissions
- Completed exchanges
- Verified backlinks
- Paid conversions

## Roadmap

### Phase 1
- MVP Launch

### Phase 2
- AI Matching
- Advanced Analytics

### Phase 3
- Guest Post Marketplace
- SEO Ecosystem
