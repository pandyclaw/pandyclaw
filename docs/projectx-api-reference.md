# ProjectX (TopStepX) API Reference

**Source**: Official docs at ~/PandyClaw/ProjectX_Code/*.pdf
**Base URL**: `https://api.topstepx.com`
**Auth**: JWT Bearer token via `POST /api/Auth/loginKey`
**Token TTL**: 24 hours, refresh via `POST /api/Auth/validate`

## Enums

### OrderType
| Value | Name |
|-------|------|
| 1 | Limit |
| 2 | Market |
| 3 | StopLimit |
| 4 | Stop |
| 5 | TrailingStop |
| 6 | JoinBid |
| 7 | JoinAsk |

### OrderSide
| Value | Name |
|-------|------|
| 0 | Bid (buy) |
| 1 | Ask (sell) |

### OrderStatus
| Value | Name |
|-------|------|
| 0 | None |
| 1 | Open |
| 2 | Filled |
| 3 | Cancelled |
| 4 | Expired |
| 5 | Rejected |
| 6 | Pending |

### PositionType
| Value | Name |
|-------|------|
| 1 | Long |
| 2 | Short |

## Endpoints

### Auth
- `POST /api/Auth/loginKey` — `{ userName, apiKey }` → `{ token }`
- `POST /api/Auth/validate` — refresh token (no body, send Bearer)

### Accounts
- `POST /api/Account/search` — `{ onlyActiveAccounts }` → `{ accounts[] }` (id, name, balance, canTrade, isVisible)

### Contracts
- `POST /api/Contract/available` — `{ live }` → `{ contracts[] }` (id, name, description, tickSize, tickValue, activeContract, symbolId)
- `POST /api/Contract/search` — `{ searchText, live }` → max 20 contracts
- `POST /api/Contract/searchById` — `{ contractId }` → single contract

### Orders
- `POST /api/Order/place` — `{ accountId, contractId, type, side, size, limitPrice?, stopPrice?, trailPrice?, customTag?, stopLossBracket?, takeProfitBracket? }` → `{ orderId }`
  - Brackets: `{ ticks: int, type: OrderType }`
  - customTag must be unique per account
- `POST /api/Order/modify` — `{ accountId, orderId, size?, limitPrice?, stopPrice?, trailPrice? }`
- `POST /api/Order/cancel` — `{ accountId, orderId }`
- `POST /api/Order/searchOpen` — `{ accountId }` → `{ orders[] }` (id, accountId, contractId, status, type, side, size, limitPrice, stopPrice, filledPrice)
- `POST /api/Order/search` — `{ accountId, startTimestamp, endTimestamp? }` → orders with symbolId, fillVolume, filledPrice, customTag

### Positions
- `POST /api/Position/searchOpen` — `{ accountId }` → `{ positions[] }` (id, accountId, contractId, type, size, averagePrice)
- `POST /api/Position/closeContract` — `{ accountId, contractId }` — close full position
- `POST /api/Position/partialCloseContract` — `{ accountId, contractId, size }` — partial close

### Trades (Fills) — KEY for commissions
- `POST /api/Trade/search` — `{ accountId, startTimestamp, endTimestamp? }` → `{ trades[] }`
  - **Fields**: id, accountId, contractId, creationTimestamp, price, profitAndLoss, **fees**, side, size, voided, orderId
  - `profitAndLoss`: null = opening leg (half-turn), number = closing leg with realized P&L
  - `fees`: actual commission per fill from the exchange (e.g. $0.62/side for MGC)
  - `voided`: if true, exclude from all calculations

### Historical Data
- `POST /api/History/retrieveBars` — `{ contractId, live, startTime, endTime, unit, unitNumber, limit, includePartialBar }` → `{ bars[] }` (t, o, h, l, c, v)
  - Unit: 1=Sec, 2=Min, 3=Hr, 4=Day, 5=Week, 6=Month
  - Max 20,000 bars per request

## Real-Time (SignalR WebSocket)
- User Hub: `https://rtc.topstepx.com/hubs/user` (auth via access_token query param)
- Market Hub: `https://rtc.topstepx.com/hubs/market`
- Subscribe: SubscribeAccounts(), SubscribeOrders(accountId), SubscribePositions(accountId), SubscribeTrades(accountId)
- Events: GatewayUserAccount, GatewayUserOrder, GatewayUserPosition, GatewayUserTrade, GatewayQuote, GatewayDepth

## Contract ID Format
- Full: `CON.F.US.{symbol}.{month}{year}` (e.g. `CON.F.US.MGC.J26`)
- Symbol ID: `F.US.{symbol}` (e.g. `F.US.MGC`)

## Verified Commission Data (from live API)
- MGC (Micro Gold): **$0.62/side** ($1.24 round trip) — confirmed via Trade/search
- Other products: use Trade/search `fees` field after first trade

## Standard Response Wrapper
All endpoints return: `{ success: boolean, errorCode: number, errorMessage: string|null }`
