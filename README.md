# IKEMEN CLUB (イケメン・クラブ)

[IKEMEN CLUB](https://ikemen.club/) is a monthly suit subscription: a brand-new three-piece suit lands at your door every month, and you keep every one. Each box also carries a dress shirt, silk tie, silk pocket square and menswear hardware. It costs $250 a month plus $35 shipping, in standard sizes S to XXXL.

This repository is the landing page at [ikemen.club](https://ikemen.club/). It is one static HTML file, styled as a manga "Harem King" route, plus the images it serves, the ad creatives that point to it, and the script that deploys it.

## Page sections

| Section | Link |
| --- | --- |
| Interactive aura scanner | [ikemen.club/#stat-simulator](https://ikemen.club/#stat-simulator) |
| Why most guys never unlock the route | [ikemen.club/#reality-check](https://ikemen.club/#reality-check) |
| How the monthly drop works | [ikemen.club/#how-it-works](https://ikemen.club/#how-it-works) |
| What's inside every box | [ikemen.club/#whats-inside](https://ikemen.club/#whats-inside) |
| FAQ | [ikemen.club/#faq](https://ikemen.club/#faq) |
| Checkout | [ikemen.club/#checkout](https://ikemen.club/#checkout) |

Every call-to-action button goes to the [subscription checkout](https://shop.ikemen.club/products/ikemen-club-sub).

## Files

| Path | What it is |
| --- | --- |
| `index.html` | The whole page. Tailwind from its CDN, Google Fonts, inline CSS and JS. |
| `Hero_Image.jpeg` | Hero image, served next to `index.html`. |
| `icon.png` | Site icon. |
| `ads/` | Ad creatives for campaigns that send traffic to the page. They are not deployed. |
| `deploy/deploy.sh` | Ships the page to the server, installs the vhost, and runs a smoke test. |
| `deploy/ikemen.club.nginx` | The nginx vhost for `ikemen.club`, with the Certbot TLS blocks. |
| `.claude/launch.json` | Local preview server for Claude Code. |

## Preview locally

```bash
python3 -m http.server 8765 --bind 127.0.0.1
```

Then open <http://127.0.0.1:8765/>.

## Deploy

```bash
./deploy/deploy.sh
```

The script copies `index.html` and `Hero_Image.jpeg` to `/var/www/IkemenClub/current`, then installs the vhost. If `nginx -t` rejects the new vhost, the script puts the previous one back. Finally it fetches the page through nginx on the server and checks that it loads. Set `DEPLOY_HOST` to deploy over a different SSH host alias. The vhost must keep both its `:80` and `:443` server blocks.

## Analytics

The page reports pageviews, dwell time, scroll depth and clicks to [SeriouslySimpleAnalytics](https://seriouslysimpleanalytics.com/). Through Google Tag Manager it also sends GA4 a `dwell_time` event for each active second, up to 400 seconds, and a `scroll_depth` event at every 10% of the page. An idsync script handles ad-network conversion tracking. The analytics account's claim file is a credential, so `.gitignore` keeps `*.private.json` out of the repository.

## More

The [wiki](https://github.com/lbesecker195/IkemenClub/wiki) covers the page sections, deploys and analytics in more detail. IKEMEN CLUB is a [Logan's Sub](https://logans-sub.com/) company.

## License

[Apache License 2.0](LICENSE)
