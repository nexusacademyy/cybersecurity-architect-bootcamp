# images

Build contexts for the images Kestrel Freight (fictional) runs. One folder per image.
The base image is pinned by digest; moving it is a decision, not an accident.

- `build.sh <name> <tag>` - repeatable build: same inputs, same image ID.
- `shipment-api/` - bench stand-in for the Shipment API (a few lines of Flask).
