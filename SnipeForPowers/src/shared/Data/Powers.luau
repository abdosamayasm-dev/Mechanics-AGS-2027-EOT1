--!nonstrict
-- The full collection: wild powers followed by fusion-only powers.
local db = require(script.Parent.PowerDatabase)
require(script.Parent.FusionPowers)(db.add)
return { list = db.list, byId = db.byId }
