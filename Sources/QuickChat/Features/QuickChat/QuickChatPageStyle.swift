import WebKit

/// Injected scripts and CSS that make chatgpt.com compact, modern, and distraction-free inside Quick Chat.
enum QuickChatPageStyle {
    /// Turns off macOS autocorrect / auto-capitalization (and inline predictions) in chatgpt.com's
    /// composer. Their suggestion bubble swallows keys while it's up, ⌥Space included, so the
    /// toggle shortcut stops working. Spell-check underlines stay. Re-applied on DOM changes,
    /// since the page re-renders the composer.
    static let noAutocorrectScript = """
    (() => {
      const apply = () => document.querySelectorAll('#prompt-textarea, [contenteditable="true"], textarea')
        .forEach(el => {
          if (el.getAttribute('autocorrect') === 'off') return;
          el.setAttribute('autocorrect', 'off');
          el.setAttribute('autocapitalize', 'off');
          el.setAttribute('writingsuggestions', 'false');
        });
      new MutationObserver(apply).observe(document, { childList: true, subtree: true });
      apply();
    })();
    """

    /// Compact layout CSS + disclaimer removal for chatgpt.com.
    static let compactModernScript = """
    (() => {
      const STYLE_ID = 'quickchat-modern-style';
      const CSS = `
        /* Sleek dark surface & subtle scrollbars */
        html, body {
          scrollbar-width: thin;
          scrollbar-color: rgba(255, 255, 255, 0.18) transparent;
        }
        ::-webkit-scrollbar { width: 5px; height: 5px; }
        ::-webkit-scrollbar-track { background: transparent; }
        ::-webkit-scrollbar-thumb {
          background: rgba(255, 255, 255, 0.16);
          border-radius: 999px;
        }
        ::-webkit-scrollbar-thumb:hover {
          background: rgba(255, 255, 255, 0.28);
        }

        /* Hide "ChatGPT can make mistakes. Check important info." disclaimer */
        [data-qc-hidden="true"] {
          display: none !important;
        }

        /* Compact top web header */
        header#page-header {
          min-height: 38px !important;
          padding-top: 6px !important;
          padding-bottom: 4px !important;
        }

        /* Compact composer textarea */
        #prompt-textarea {
          min-height: 20px !important;
          padding-top: 2px !important;
          padding-bottom: 2px !important;
          margin-top: 0 !important;
          margin-bottom: 0 !important;
          line-height: 1.3 !important;
        }

        #prompt-textarea p {
          margin-top: 0 !important;
          margin-bottom: 0 !important;
        }
      `;

      const injectStyle = () => {
        if (document.getElementById(STYLE_ID)) return;
        const parent = document.head || document.documentElement;
        if (!parent) return;
        const style = document.createElement('style');
        style.id = STYLE_ID;
        style.textContent = CSS;
        parent.appendChild(style);
      };

      const compactComposer = () => {
        const textarea = document.querySelector('#prompt-textarea');
        if (!textarea) return;

        textarea.style.setProperty('min-height', '20px', 'important');
        textarea.style.setProperty('padding-top', '2px', 'important');
        textarea.style.setProperty('padding-bottom', '2px', 'important');

        // Walk up to find the rounded composer card without relying on <form>
        let el = textarea.parentElement;
        let card = null;
        for (let i = 0; i < 6 && el && el !== document.body; i++, el = el.parentElement) {
          const cs = getComputedStyle(el);
          const radius = parseFloat(cs.borderRadius) || 0;
          const bg = cs.backgroundColor;
          const hasBg = bg && bg !== 'rgba(0, 0, 0, 0)' && bg !== 'transparent';
          if (radius >= 14 && hasBg) {
            card = el;
            break;
          }
          el.style.setProperty('min-height', '0px', 'important');
          el.style.setProperty('padding-top', '0px', 'important');
          el.style.setProperty('padding-bottom', '0px', 'important');
          el.style.setProperty('margin-top', '0px', 'important');
          el.style.setProperty('margin-bottom', '0px', 'important');
        }

        if (card) {
          card.style.setProperty('min-height', '0px', 'important');
          card.style.setProperty('padding-top', '5px', 'important');
          card.style.setProperty('padding-bottom', '5px', 'important');
          card.style.setProperty('padding-left', '10px', 'important');
          card.style.setProperty('padding-right', '10px', 'important');
          card.style.setProperty('border-radius', '16px', 'important');
          card.style.setProperty('row-gap', '2px', 'important');
          card.style.setProperty('gap', '2px', 'important');

          // Tighten immediate outer wrapper below the card too
          const outer = card.parentElement;
          if (outer && outer !== document.body) {
            outer.style.setProperty('padding-bottom', '4px', 'important');
            outer.style.setProperty('padding-top', '0px', 'important');
          }
        }
      };

      const hideDisclaimer = () => {
        const candidates = document.querySelectorAll('div, span, p');
        for (const el of candidates) {
          if (el.dataset.qcHidden === 'true') continue;
          if (el.closest('[data-message-author-role]')) continue;
          if (el.querySelector('[data-message-author-role], [data-testid*="conversation-turn"], form, #prompt-textarea, main, article')) continue;
          const text = el.textContent?.trim();
          if (!text || text.length > 75) continue;
          if (!/^chatgpt can make mistakes/i.test(text)) continue;
          el.dataset.qcHidden = 'true';
        }
      };

      let scheduled = false;
      const onMutation = () => {
        injectStyle();
        if (scheduled) return;
        scheduled = true;
        requestAnimationFrame(() => {
          scheduled = false;
          compactComposer();
          hideDisclaimer();
        });
      };

      new MutationObserver(onMutation).observe(document.documentElement || document, {
        childList: true,
        subtree: true,
      });

      injectStyle();
      if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', () => {
          injectStyle();
          compactComposer();
          hideDisclaimer();
        }, { once: true });
      } else {
        compactComposer();
        hideDisclaimer();
      }
    })();
    """

    @MainActor
    static func userScripts() -> [WKUserScript] {
        [
            WKUserScript(source: noAutocorrectScript, injectionTime: .atDocumentStart, forMainFrameOnly: true),
            WKUserScript(source: compactModernScript, injectionTime: .atDocumentStart, forMainFrameOnly: true),
        ]
    }
}
