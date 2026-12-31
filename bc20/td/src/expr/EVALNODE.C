/* target: ovr084 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr086 */
/* EVALNODE.C: works out the tree that the parser of an expression has built. OPERATE.C takes this file in in Turbo Debugger for
   Windows */
#include "EXPRPAS.H"

/* works out node NUMBER and all below it. Nothing happens after an error */
void far pascal evaluateNode(char number)
{
	node *p;
	int flags;

	if (number == NO_NODE || expressionError != NO_ERROR)
		return;
	p = &nodeList[number];
	flags = p->flags;
	switch (p->kind) {
	case NK_OPERAND:
		if (flags & NF_COPROCESSOR) {
			if (p->op == FN_MEMAVAIL)
				p->v.n = heapMemoryLeft();
			else if (p->op == FN_MAXAVAIL)
				p->v.n = largestFreeBlock();
			break;
		}
		addFrame(p);
		if (flags & NF_MEMBER) {
			member far *m = memberAt(p->at.offset);

			if (has(m->bits, MB_STATIC_FUNCTION))
				p->flags |= NF_STATIC;
			placeStaticMember(m, &p->at);
			currentClass = typeOfObject(&currentObject, p->v.i[0]);
			flags &= ~NF_MEMBER;
		}
		if (flags & NF_BY_ADDRESS) {
			followFarPointer(&p->at);
			flags &= ~NF_BY_ADDRESS;
		}
		if (flags & (NF_MEMORY | NF_REGISTER)) {
			if (classOfType(p->type) != TC_FUNCTION)
				loadNodeValue(p, 1);
		}
		break;
	case NK_OPERATOR:
		evaluateNode(p->left);
		if (p->left >= 0) {
			if (p->right >= 0) {
				skipDepth++;
				if (p->op == OP_LOGICAL_AND || p->op == OP_LOGICAL_OR)
					logicalOperator(number);
				else {
					evaluateNode(p->right);
					if (p->op == OP_ASSIGN)
						applyAssignment(number);
					else if (p->op == OP_DOT) {
						useMemberPointer(number);
						postfixOperatorStep(number);
					} else
						applyTwoOperands(number);
				}
				skipDepth--;
			} else
				postfixOperatorStep(number);
		} else if (p->right >= 0) {
			evaluateNode(p->right);
			doUnaryOperation(number);
		}
		break;
	case NK_CALL:
		evaluateNode(p->left);
		callNode(number);
		break;
	case NK_CAST:
		evaluateNode(p->right);
		castValue(number);
		break;
	case NK_RETYPE:
		evaluateNode(p->right);
		nodeList[p->right].type = p->type;
		*p = nodeList[p->right];
#ifdef BC30
		if (p->flags & (NF_MEMORY | NF_REGISTER))
			loadNodeHere(p, 1);
#endif
		break;
	case NK_CONDITION:
		evaluateNode(p->left);
		chooseOperator(number);
		break;
	case NK_CHECK:
		checkRange(number);
		break;
	}
	p->kind = NK_DONE;
}

/* works out the tree whose top is node NUMBER, with the ++ or -- that is done after it */
void far pascal evaluateTree(char number)
{
	skipDepth = postIncrement = 0;
	evaluateNode(number);
	if (postIncrement)
		finishPendingSteps();
	if (language == LANGUAGE_ASM)
		loadWordValue(&nodeList[number]);
}
