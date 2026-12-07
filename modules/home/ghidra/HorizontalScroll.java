// Turns touchpad sideways scrolling into real horizontal scrolling in Ghidra on Linux.
//
// On X11, Java reports sideways scrolling as presses of mouse buttons 4 (left)
// and 5 (right). This script installs a listener that catches those presses and
// scrolls the panel under the pointer sideways instead.
//
// Run it once per Ghidra session. Running it again turns it off.
// Remove the mouse bindings from "Previous/Next Location in History" first,
// otherwise each swipe will also jump through your history.
//
//@category Interface
//@menupath Tools.Toggle Horizontal Scroll

import java.awt.AWTEvent;
import java.awt.Component;
import java.awt.Toolkit;
import java.awt.event.AWTEventListener;
import java.awt.event.MouseEvent;
import java.awt.event.AWTEventListenerProxy;

import javax.swing.JScrollBar;
import javax.swing.JScrollPane;
import javax.swing.SwingUtilities;

import ghidra.app.script.GhidraScript;

public class HorizontalScroll extends GhidraScript {

	// Pixels to move per scroll "click". Touchpads send lots of small clicks,
	// so keep this modest. Raise it if scrolling feels slow.
	private static final int PIXELS_PER_CLICK = 24;

	// Set to true if the direction feels backwards (e.g. with natural scrolling).
	private static final boolean INVERT = false;

	// Java button numbers for sideways scrolling on X11.
	private static final int BUTTON_SCROLL_LEFT = 4;
	private static final int BUTTON_SCROLL_RIGHT = 5;

	// Ghidra recompiles scripts into new classes, so a static field won't survive
	// between runs. Mark our listener with a property name and find it that way.
	private static final String MARKER = "ghidra.horizontalScrollListener";

	@Override
	protected void run() throws Exception {
		Toolkit toolkit = Toolkit.getDefaultToolkit();

		AWTEventListener existing = findExisting(toolkit);
		if (existing != null) {
			toolkit.removeAWTEventListener(existing);
			println("Horizontal scrolling turned OFF.");
			return;
		}

		toolkit.addAWTEventListener(new Listener(), AWTEvent.MOUSE_EVENT_MASK);
		println("Horizontal scrolling turned ON. Run this script again to turn it off.");
	}

	private static AWTEventListener findExisting(Toolkit toolkit) {
		for (AWTEventListener l : toolkit.getAWTEventListeners()) {
			AWTEventListener inner =
				(l instanceof AWTEventListenerProxy p) ? p.getListener() : l;
			if (inner.toString().equals(MARKER)) {
				return inner;
			}
		}
		return null;
	}

	private static class Listener implements AWTEventListener {

		@Override
		public void eventDispatched(AWTEvent event) {
			if (!(event instanceof MouseEvent e)) {
				return;
			}
			int button = e.getButton();
			if (button != BUTTON_SCROLL_LEFT && button != BUTTON_SCROLL_RIGHT) {
				return;
			}
			// Swallow press/release/click so nothing else reacts to them.
			e.consume();
			if (e.getID() != MouseEvent.MOUSE_PRESSED) {
				return;
			}

			Component c = e.getComponent();
			JScrollBar bar = findHorizontalBar(c);
			if (bar == null) {
				return;
			}

			int direction = (button == BUTTON_SCROLL_RIGHT) ? 1 : -1;
			if (INVERT) {
				direction = -direction;
			}
			int step = Math.max(bar.getUnitIncrement(direction), PIXELS_PER_CLICK);
			bar.setValue(bar.getValue() + direction * step);
		}

		// Walk up from the component until we find a scroll pane that can
		// actually scroll sideways (handles nested scroll panes).
		private static JScrollBar findHorizontalBar(Component c) {
			while (c != null) {
				JScrollPane pane =
					(JScrollPane) SwingUtilities.getAncestorOfClass(JScrollPane.class, c);
				if (pane == null) {
					return null;
				}
				JScrollBar bar = pane.getHorizontalScrollBar();
				if (bar != null && bar.isVisible() &&
					bar.getMaximum() - bar.getVisibleAmount() > bar.getMinimum()) {
					return bar;
				}
				c = pane.getParent();
			}
			return null;
		}

		@Override
		public String toString() {
			return MARKER;
		}
	}
}
