# Checking a plugin's UI in a browser

Any browser tool works: by hand, Playwright, Codeception with Selenium, or the browser tool of your editor or agent.
Reset the data first (`harness/reset.sh`).

| Problem | What to do |
|---|---|
| Element references go stale after a click | Mautic loads pages over AJAX. Navigate to URLs directly (`/s/<route>/view/{id}`) and look elements up again after every change. |
| The Symfony debug toolbar covers the bottom of the page and catches clicks | Hide it after each load: `document.querySelector('.sf-toolbar')?.style.setProperty('display', 'none')`. Its `/_wdt/...` 404s in the console are harmless. |
| "Save & Close" lives in a dropdown whose item goes stale | Submit with `document.querySelector('form').submit()` or use "Apply". |
| Dropdown items vanish before the click | Open the dropdown, then look the item up again. |
| Overlapping elements | Use a viewport of at least 1280×1024. |
| Table text missing from accessibility snapshots | Take a screenshot. |
| Global search ignores a value set by script | Focus `#globalSearchInput` first, then set the value, then trigger `keyup`. |
| An admin theme is installed | Check with it off too: the plugin must also work in Mautic's own look. |

Some embedded browsers block Mautic's stylesheets or scripts (`ERR_BLOCKED_BY_CLIENT`). Use a standalone browser
(Playwright's Chromium) when pages look unstyled.

In the pull request, list each flow checked with its result, and add screenshots of visual changes.
