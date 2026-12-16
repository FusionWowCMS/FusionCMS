<div class="acp-panel">
	<div class="acp-panel-head">{lang('new_teleport_location', 'teleport')}</div>

	<div class="acp-panel-body">
		<form role="form" onSubmit="Teleport.create(this); return false" id="submit_form">

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="name">{lang('location_name', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="name" id="name"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="description">{lang('description', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="description" id="description"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="realm">{lang('realm', 'teleport')}</label>
				<div class="acp-control">
					<select class="form-control acp-select w-full px-2 h-10 py-2 px-3" id="realm" name="realm"
						{foreach from=$realms item=realm}>
							<option class="form-control" value="{$realm->getId()}">{$realm->getName()}</option>
						{/foreach}
					</select>
				</div>
			</div>

			<div class="acp-field row mb-3">
				<label class="acp-label col-form-label" for="priceType">{lang('price_type', 'teleport')}</label>
				<div class="acp-control">
					<select class="form-control acp-select w-full px-2 h-10 py-2 px-3" id="priceType" name="priceType" onChange="Teleport.changePrice(this)">
						<option value="free">{lang('free', 'teleport')}</option>
						<option value="vp">{lang('vp', 'teleport')}</option>
						<option value="dp">{lang('dp', 'teleport')}</option>
						<option value="gold">{lang('gold', 'teleport')}</option>
					</select>
				</div>
			</div>

			<div id="vp_price" style="display:none;">
				<div class="acp-field row mb-3">
					<label class="acp-label col-form-label" for="vpCost">{lang('vp_price', 'teleport')}</label>
					<div class="acp-control">
						<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 999999999999 }'>
							<div class="input-group">
								<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="vpCost" id="vpCost" value="0"/>
								<div class="spinner-buttons btn-group-vertical">
									<button type="button" class="btn spinner-up btn-xs btn-default">
										<i class="fa-duotone fa-angle-up"></i>
									</button>
									<button type="button" class="btn spinner-down btn-xs btn-default">
										<i class="fa-duotone fa-angle-down"></i>
									</button>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div id="dp_price" style="display:none;">
				<div class="acp-field row mb-3">
					<label class="acp-label col-form-label" for="dpCost">{lang('dp_price', 'teleport')}</label>
					<div class="acp-control">
						<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 999999999999 }'>
							<div class="input-group">
								<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="dpCost" id="dpCost" value="0"/>
								<div class="spinner-buttons btn-group-vertical">
									<button type="button" class="btn spinner-up btn-xs btn-default">
										<i class="fa-duotone fa-angle-up"></i>
									</button>
									<button type="button" class="btn spinner-down btn-xs btn-default">
										<i class="fa-duotone fa-angle-down"></i>
									</button>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div id="gold_price" style="display:none;">
				<div class="acp-field row mb-3">
					<label class="acp-label col-form-label" for="goldCost">{lang('gold_price', 'teleport')}</label>
					<div class="acp-control">
						<div data-plugin-spinner data-plugin-options='{ "min": 0, "max": 999999999999 }'>
							<div class="input-group">
								<input class="spinner-input form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="goldCost" id="goldCost" value="0"/>
								<div class="spinner-buttons btn-group-vertical">
									<button type="button" class="btn spinner-up btn-xs btn-default">
										<i class="fa-duotone fa-angle-up"></i>
									</button>
									<button type="button" class="btn spinner-down btn-xs btn-default">
										<i class="fa-duotone fa-angle-down"></i>
									</button>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="x">{lang('x_coordinate', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="x" id="x"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="y">{lang('y_coordinate', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="y" id="y"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="z">{lang('z_coordinate', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="z" id="z"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="orientation">{lang('orientation', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="orientation" id="orientation"/>
				</div>
			</div>

			<div class="acp-field row">
				<label class="acp-label col-form-label" for="mapId">{lang('map_id', 'teleport')}</label>
				<div class="acp-control">
					<input class="form-control acp-input w-full px-2 h-10 py-2 px-3" type="text" name="mapId" id="mapId"/>
				</div>
			</div>

			<div class="acp-field row mb-3">
				<label class="acp-label col-form-label" for="required_faction">{lang('required_faction', 'teleport')}</label>
				<div class="acp-control">
					<select class="form-control acp-select w-full px-2 h-10 py-2 px-3" id="required_faction" name="required_faction">
						<option value="0">{lang('any', 'teleport')}</option>
						<option value="1">{lang('alliance', 'teleport')}</option>
						<option value="2">{lang('horde', 'teleport')}</option>
						<option value="3">{lang('neutral', 'teleport')}</option>
					</select>
				</div>
			</div>

			<button type="submit" class="btn btn-secondary justify-center h-8 px-3 py-2{lang('submit_location',">'teleport')}</button>
	</div>
	</form>
</div>