import { Controller } from "@hotwired/stimulus"

const DRAG_THRESHOLD = 4 // px before drag mode activates

export default class extends Controller {
  static targets = ["form", "fromCoord", "toCoord", "promotionChoice"]
  static values  = { matchId: Number, myTurn: Boolean, mySide: String }

  connect() {
    this.reset()
  }

  disconnect() {
    this.cancelDrag()
  }

  // ── Pointer down: start a potential drag or click ──────────────────────────

  pointerDown(event) {
    if (!this.myTurnValue) return

    const square = event.currentTarget
    const piece  = square.querySelector(".chess-piece")
    if (!piece) return
    if (piece.dataset.side !== this.mySideValue) return

    event.preventDefault()
    square.setPointerCapture(event.pointerId)

    this.fromSquare  = square
    this.startX      = event.clientX
    this.startY      = event.clientY
    this.dragging    = false

    square.classList.add("chess-square--selected")

    this.onPointerMove = this.pointerMove.bind(this)
    this.onPointerUp   = this.pointerUp.bind(this)
    square.addEventListener("pointermove", this.onPointerMove)
    square.addEventListener("pointerup",   this.onPointerUp)
  }

  // ── Pointer move: once threshold crossed, create ghost and drag ────────────

  pointerMove(event) {
    if (!this.fromSquare) return

    const dx = event.clientX - this.startX
    const dy = event.clientY - this.startY

    if (!this.dragging && Math.hypot(dx, dy) > DRAG_THRESHOLD) {
      this.dragging = true
      this.createGhost(this.fromSquare, event)
    }

    if (this.dragging) {
      this.moveGhost(event.clientX, event.clientY)
      this.highlightDropTarget(event)
    }
  }

  // ── Pointer up: drop (drag) or click-to-select/move ───────────────────────

  pointerUp(event) {
    if (!this.fromSquare) return

    const fromSquare = this.fromSquare
    fromSquare.removeEventListener("pointermove", this.onPointerMove)
    fromSquare.removeEventListener("pointerup",   this.onPointerUp)

    if (this.dragging) {
      // Drop mode: find the square under the pointer
      this.ghost?.remove()
      this.ghost = null

      const dropTarget = this.squareAtPoint(event.clientX, event.clientY)

      this.clearHighlight()
      this.clearSelection()
      this.dragging = false
      this.fromSquare = null

      if (dropTarget && dropTarget !== fromSquare) {
        this.submit(fromSquare.dataset.coord, dropTarget.dataset.coord)
      }
    } else {
      // Click mode: first click selects, second click moves
      if (this.clickSelected) {
        const toSquare = fromSquare  // pointerUp square is the same as pointerDown in a click
        // This path is for click-on-same-square = deselect
        // For click-to-move, see boardClick below
        this.clearSelection()
        this.clickSelected = null
        this.fromSquare = null
      } else {
        // First click: mark as selected and wait for a second click on another square
        this.clickSelected = fromSquare
        this.fromSquare = null
        // keep the selection highlight on
      }
    }
  }

  // ── Click anywhere on the board for click-to-move second half ─────────────

  boardClick(event) {
    if (!this.clickSelected) return
    if (!this.myTurnValue) return

    const toSquare = event.target.closest(".chess-square")
    if (!toSquare) { this.clearAll(); return }

    if (toSquare === this.clickSelected) {
      this.clearAll()
      return
    }

    const fromCoord = this.clickSelected.dataset.coord
    this.clearAll()
    this.submit(fromCoord, toSquare.dataset.coord)
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  createGhost(square, event) {
    const piece = square.querySelector(".chess-piece")
    if (!piece) return

    this.ghost = piece.cloneNode(true)
    this.ghost.classList.add("chess-piece--ghost")
    document.body.appendChild(this.ghost)
    this.moveGhost(event.clientX, event.clientY)
  }

  moveGhost(x, y) {
    if (!this.ghost) return
    this.ghost.style.left = `${x}px`
    this.ghost.style.top  = `${y}px`
  }

  highlightDropTarget(event) {
    const sq = this.squareAtPoint(event.clientX, event.clientY)
    if (sq === this.hoveredSquare) return

    this.hoveredSquare?.classList.remove("chess-square--hover")
    this.hoveredSquare = sq
    sq?.classList.add("chess-square--hover")
  }

  clearHighlight() {
    this.hoveredSquare?.classList.remove("chess-square--hover")
    this.hoveredSquare = null
  }

  clearSelection() {
    this.fromSquare?.classList.remove("chess-square--selected")
    this.clickSelected?.classList.remove("chess-square--selected")
  }

  clearAll() {
    this.clearHighlight()
    this.clearSelection()
    this.clickSelected = null
    this.fromSquare    = null
    this.dragging      = false
  }

  cancelDrag() {
    this.ghost?.remove()
    this.ghost = null
    this.clearAll()
  }

  squareAtPoint(x, y) {
    // Temporarily hide ghost so elementFromPoint works through it
    if (this.ghost) this.ghost.style.display = "none"
    const el = document.elementFromPoint(x, y)
    if (this.ghost) this.ghost.style.display = ""
    return el?.closest(".chess-square")
  }

  submit(fromCoord, toCoord) {
    this.fromCoordTarget.value        = fromCoord
    this.toCoordTarget.value          = toCoord
    this.promotionChoiceTarget.value  = ""
    this.formTarget.requestSubmit()
  }

  reset() {
    this.fromSquare    = null
    this.clickSelected = null
    this.hoveredSquare = null
    this.ghost         = null
    this.dragging      = false
    this.startX        = 0
    this.startY        = 0
  }
}
