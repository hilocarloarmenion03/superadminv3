// Clean-room v1 initial Merchandise event envelope and payload validation.
// Input expected scope MUST be resolved by authenticated server registry; this module is not authentication,
// authorization, durable deduplication, accounting validation or ETL. Corrections/allocations/other events not yet supported.
export function validateEvent(event, expected) {
  const fail=(reason)=>{throw new Error(reason)};
  const shape=(o,keys)=>{if(!o||typeof o!=="object"||Array.isArray(o)||Object.keys(o).length!==keys.length||keys.some(k=>!Object.hasOwn(o,k)))fail("invalid fields");};
  const id=(v)=>typeof v==="string"&&/^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$/.test(v);
  const stamp=(v)=>typeof v==="string"&&/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/.test(v)&&Number.isFinite(Date.parse(v))&&new Date(v).toISOString()===v;
  const minor=(v)=>typeof v==="string"&&/^(0|[1-9]\d{0,18}|-[1-9]\d{0,18})$/.test(v)&&BigInt(v)>=-9223372036854775808n&&BigInt(v)<=9223372036854775807n;
  const positive=(v)=>minor(v)&&BigInt(v)>0n;
  shape(event,["contract_version","schema_version","source_namespace","environment","department","event_id","event_type","entity_type","entity_id","entity_version","effect_key","occurred_at","recorded_at","payload"]);
  if(event.contract_version!==1||event.schema_version!==1)fail("unsupported version");
  if(!expected||!id(expected.source_namespace)||!["classroom","local","ci"].includes(expected.environment)||expected.department!=="merchandise"||event.source_namespace!==expected.source_namespace||event.environment!==expected.environment||event.department!==expected.department)fail("source scope mismatch");
  if(!id(event.event_id)||!id(event.entity_id)||!id(event.effect_key)||!Number.isSafeInteger(event.entity_version)||event.entity_version<1)fail("invalid identity");
  if(!stamp(event.occurred_at)||!stamp(event.recorded_at)||Date.parse(event.occurred_at)>Date.parse(event.recorded_at))fail("invalid time");
  const p=event.payload;
  switch(event.event_type){
    case "order.line.accepted":
      if(event.entity_type!=="order_line")fail("entity mismatch");
      shape(p,["order_id","customer_key","sku_id","offer_version_id","quantity","unit","net_minor","currency"]);
      if(![p.order_id,p.customer_key,p.sku_id,p.offer_version_id].every(id)||!positive(p.quantity)||p.unit!=="each"||!minor(p.net_minor)||BigInt(p.net_minor)<0n||p.currency!=="PHP")fail("invalid order");
      break;
    case "sale.line.fulfilled":
      if(event.entity_type!=="fulfillment_line")fail("entity mismatch");
      shape(p,["order_line_id","shipment_line_id","quantity","unit","net_minor","currency"]);
      if(![p.order_line_id,p.shipment_line_id].every(id)||!positive(p.quantity)||p.unit!=="each"||!minor(p.net_minor)||BigInt(p.net_minor)<0n||p.currency!=="PHP")fail("invalid fulfillment");
      break;
    case "money.verified":
      if(event.entity_type!=="money_event")fail("entity mismatch");
      shape(p,["provider_account_key","provider_effect_id","kind","signed_minor","currency"]);
      if(![p.provider_account_key,p.provider_effect_id].every(id)||!minor(p.signed_minor)||p.currency!=="PHP"||!["charge","refund"].includes(p.kind)||(p.kind==="charge"?BigInt(p.signed_minor)<=0n:BigInt(p.signed_minor)>=0n))fail("invalid money");
      break;
    case "stock.movement.recorded":
      if(event.entity_type!=="stock_movement")fail("entity mismatch");
      shape(p,["currency","movement_kind","quantity","sku_id","source_record_key","unit"]);
      if(!id(p.sku_id)||!id(p.source_record_key)||!minor(p.quantity)||p.unit!=="each"||p.currency!=="PHP"||!["receipt","dispatch","return","count_loss","replacement_dispatch","recovery"].includes(p.movement_kind)||(["receipt","return","recovery"].includes(p.movement_kind)?BigInt(p.quantity)<=0n:BigInt(p.quantity)>=0n))fail("invalid stock movement");
      break;
    case "supplier.payable.recognized":
      if(event.entity_type!=="supplier_payable")fail("entity mismatch");
      shape(p,["amount_minor","commitment_key","currency","due_on","receipt_key","supplier_key"]);
      if(![p.commitment_key,p.receipt_key,p.supplier_key].every(id)||!positive(p.amount_minor)||p.currency!=="PHP"||typeof p.due_on!=="string"||!/^\d{4}-\d{2}-\d{2}$/.test(p.due_on)||!stamp(p.due_on+"T00:00:00.000Z"))fail("invalid payable");
      break;
    case "supplier.settlement.confirmed":
      if(event.entity_type!=="supplier_settlement")fail("entity mismatch");
      shape(p,["amount_minor","currency","payable_key","provider_effect_key","supplier_key"]);
      if(![p.payable_key,p.provider_effect_key,p.supplier_key].every(id)||!positive(p.amount_minor)||p.currency!=="PHP")fail("invalid settlement");
      break;
    case "supplier.advance.confirmed":
      if(event.entity_type!=="supplier_advance")fail("entity mismatch");
      shape(p,["amount_minor","commitment_key","currency","provider_effect_key","supplier_key"]);
      if(![p.commitment_key,p.provider_effect_key,p.supplier_key].every(id)||!positive(p.amount_minor)||p.currency!=="PHP")fail("invalid advance");
      break;
    case "supplier.balance.closed":
      if(event.entity_type!=="supplier_balance")fail("entity mismatch");
      shape(p,["advance_key","advance_minor","cash_minor","currency","gross_minor","payable_key","provider_effect_key","supplier_key"]);
      if(![p.advance_key,p.payable_key,p.provider_effect_key,p.supplier_key].every(id)||!positive(p.advance_minor)||!positive(p.gross_minor)||!minor(p.cash_minor)||BigInt(p.cash_minor)<0n||BigInt(p.advance_minor)+BigInt(p.cash_minor)!==BigInt(p.gross_minor)||(BigInt(p.cash_minor)===0n)!==(p.provider_effect_key==="none")||p.currency!=="PHP")fail("invalid balance closure");
      break;
    case "customer.refund.confirmed":
      if(event.entity_type!=="refund_operation")fail("entity mismatch");
      shape(p,["amount_minor","charge_key","currency","order_line_key","provider_effect_key"]);
      if(![p.charge_key,p.order_line_key,p.provider_effect_key].every(id)||!positive(p.amount_minor)||p.currency!=="PHP")fail("invalid refund");
      break;
    case "sale.cost.recorded":
      if(event.entity_type!=="sale_cost"||event.entity_id!==p.stock_movement_id)fail("entity mismatch");
      shape(p,["cost_kind","cost_minor","currency","fulfillment_line_id","quantity","stock_movement_id","unit"]);
      if(![p.fulfillment_line_id,p.stock_movement_id].every(id)||!minor(p.cost_minor)||BigInt(p.cost_minor)<0n||!positive(p.quantity)||!["delivery","return"].includes(p.cost_kind)||p.currency!=="PHP"||p.unit!=="each")fail("invalid acquisition cost");
      break;
    case "shipping.refund.confirmed":
      if(event.entity_type!=="refund_operation")fail("entity mismatch");
      shape(p,["amount_minor","charge_key","currency","obligation_id","order_id","provider_effect_key"]);
      if(![p.charge_key,p.obligation_id,p.order_id,p.provider_effect_key].every(id)||!positive(p.amount_minor)||p.currency!=="PHP")fail("invalid shipping refund");
      break;
    case "sale.adjustment.recorded":
      if(event.entity_type!=="sale_adjustment"||event.entity_id!==p.refund_key)fail("entity mismatch");
      shape(p,["currency","refund_key","fulfillment_line_id","reduction_minor"]);
      if(![p.refund_key,p.fulfillment_line_id].every(id)||!minor(p.reduction_minor)||BigInt(p.reduction_minor)<0n||p.currency!=="PHP")fail("invalid recognition adjustment");
      break;
    case "shipment.line.shortfall_resolved":
      if(event.entity_type!=="shipment_line"||event.entity_id!==p.shipment_line_id)fail("entity mismatch");
      shape(p,["currency","order_line_id","shipment_line_id","stock_movement_id","received_quantity","missing_quantity","received_minor","missing_minor","received_cost_minor","missing_cost_minor","refund_key","unit"]);
      if(![p.order_line_id,p.shipment_line_id,p.stock_movement_id,p.refund_key].every(id)||![p.received_quantity,p.missing_quantity,p.received_minor,p.missing_minor,p.received_cost_minor,p.missing_cost_minor].every(v=>minor(v)&&BigInt(v)>=0n)||BigInt(p.received_quantity)+BigInt(p.missing_quantity)<=0n||p.currency!=="PHP"||p.unit!=="each")fail("invalid shortfall");
      break;
    default: fail("unsupported event");
  }
  return true;
}
